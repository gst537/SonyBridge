#include "MacOSBluetoothConnector.h"

MacOSBluetoothConnector::MacOSBluetoothConnector()
{
    
}
MacOSBluetoothConnector::~MacOSBluetoothConnector()
{
    // A failed or remotely closed connection can leave a finished-but-joinable std::thread even when
    // isConnected() is false. Always perform the idempotent cleanup before the thread is destroyed.
    disconnect();
}

@interface AsyncCommDelegate : NSObject <IOBluetoothRFCOMMChannelDelegate> {
@public
    MacOSBluetoothConnector* delegateCPP;
    BOOL openFinished;
    IOReturn openStatus;
}
@end

@implementation AsyncCommDelegate {
}
- (void)rfcommChannelClosed:(IOBluetoothRFCOMMChannel *)rfcommChannel{
#ifdef SHC_DEBUG_PROTOCOL
    fprintf(stderr, "[connect] rfcommChannelClosed\n");
#endif
    delegateCPP->handleChannelClosed();
}

- (void)rfcommChannelOpenComplete:(IOBluetoothRFCOMMChannel *)rfcommChannel status:(IOReturn)error {
    openFinished = YES;
    openStatus = error;
#ifdef SHC_DEBUG_PROTOCOL
    fprintf(stderr, "[connect] rfcommChannelOpenComplete status=0x%x\n", error);
#endif
}

-(void)rfcommChannelData:(IOBluetoothRFCOMMChannel *)rfcommChannel data:(void *)dataPointer length:(size_t)dataLength
{
    delegateCPP->enqueueReceivedData((const unsigned char*)dataPointer, dataLength);
}

@end

#ifdef SHC_DEBUG_PROTOCOL
static void _debugHexDump(const char* label, const char* buf, size_t length)
{
    fprintf(stderr, "[%s] ", label);
    for (size_t i = 0; i < length; i++)
    {
        fprintf(stderr, "%02x ", (unsigned char)buf[i]);
    }
    fprintf(stderr, "\n");
}
#endif

int MacOSBluetoothConnector::send(char* buf, size_t length)
{
#ifdef SHC_DEBUG_PROTOCOL
    _debugHexDump("send", buf, length);
#endif
    IOBluetoothRFCOMMChannel *channel = nil;
    {
        std::lock_guard<std::mutex> g(channelMtx);
        channel = (__bridge IOBluetoothRFCOMMChannel*)rfcommchannel;
    }
    if (channel == nil) throw RecoverableException("Bluetooth connection is closed", false);
    [channel writeSync:(void*)buf length:length];
    return (int)length;
}


void MacOSBluetoothConnector::connectToMac(MacOSBluetoothConnector* macOSBluetoothConnector, std::promise<void> connectPromise)
{
    // Legacy helper kept for API compatibility if needed
    connectPromise.set_value();
}

void MacOSBluetoothConnector::connect(const std::string& addrStr){
    // Reconnects must reap the previous connection first.
    disconnect();

    // convert mac address to nsstring
    NSString *addressNSString = [NSString stringWithCString:addrStr.c_str() encoding:[NSString defaultCStringEncoding]];
    // get device based on mac address
    IOBluetoothDevice *device = [IOBluetoothDevice deviceWithAddressString:addressNSString];
    if (!device) {
        throw RecoverableException("Device not found.", false);
    }
    if (![device isConnected]) {
        [device openConnection];
    }

    // try the v1 service UUID first, then fall back to the v2 (newer-generation) UUID.
    IOBluetoothSDPUUID *sppServiceUUIDV1 = [IOBluetoothSDPUUID uuidWithBytes:(void*)SERVICE_UUID_IN_BYTES length: 16];
    IOBluetoothSDPServiceRecord *sppServiceRecord = [device getServiceRecordForUUID:sppServiceUUIDV1];
    SonyProtocolVersion proto = SonyProtocolVersion::V1;

    if (sppServiceRecord == nil) {
        IOBluetoothSDPUUID *sppServiceUUIDV2 = [IOBluetoothSDPUUID uuidWithBytes:(void*)SERVICE_UUID_V2_IN_BYTES length: 16];
        sppServiceRecord = [device getServiceRecordForUUID:sppServiceUUIDV2];
        proto = SonyProtocolVersion::V2;
    }

    // If cached SDP service record is missing or expired after sleep/reconnect, force a fresh SDP query.
    if (sppServiceRecord == nil) {
        [device performSDPQuery:nil];
        sppServiceRecord = [device getServiceRecordForUUID:sppServiceUUIDV1];
        proto = SonyProtocolVersion::V1;
        if (sppServiceRecord == nil) {
            IOBluetoothSDPUUID *sppServiceUUIDV2 = [IOBluetoothSDPUUID uuidWithBytes:(void*)SERVICE_UUID_V2_IN_BYTES length: 16];
            sppServiceRecord = [device getServiceRecordForUUID:sppServiceUUIDV2];
            proto = SonyProtocolVersion::V2;
        }
    }

    if (sppServiceRecord == nil) {
        throw RecoverableException("Couldn't find the Sony service record on this device (neither protocol version) - is this a supported headset?", false);
    }

    // get rfcommChannelID from sppServiceRecord
    UInt8 rfcommChannelID = 0;
    IOReturn channelIdStatus = [sppServiceRecord getRFCOMMChannelID:&rfcommChannelID];
    if (channelIdStatus != kIOReturnSuccess) {
        [device performSDPQuery:nil];
        channelIdStatus = [sppServiceRecord getRFCOMMChannelID:&rfcommChannelID];
    }
    if (channelIdStatus != kIOReturnSuccess) {
        throw RecoverableException("Found the Sony service record, but it has no RFCOMM channel.", false);
    }

    __block IOReturn asyncResult = kIOReturnError;
    __block IOBluetoothRFCOMMChannel *channel = nil;
    __block AsyncCommDelegate* asyncCommDelegate = nil;

    void (^openBlock)(void) = ^{
        asyncCommDelegate = [[AsyncCommDelegate alloc] init];
        asyncCommDelegate->delegateCPP = this;
        asyncCommDelegate->openFinished = NO;
        asyncCommDelegate->openStatus = kIOReturnError;
        asyncResult = [device openRFCOMMChannelAsync:&channel withChannelID:rfcommChannelID delegate:asyncCommDelegate];
        NSLog(@"[MacOSBluetoothConnector] openRFCOMMChannelAsync channelID=%d result=0x%x", (int)rfcommChannelID, asyncResult);
    };

    if ([NSThread isMainThread]) {
        openBlock();
    } else {
        dispatch_sync(dispatch_get_main_queue(), openBlock);
    }

    if (asyncResult != kIOReturnSuccess) {
        throw RecoverableException("Could not initiate RFCOMM connection.", false);
    }

    NSDate *deadline = [NSDate dateWithTimeIntervalSinceNow:6.0];
    while (!asyncCommDelegate->openFinished && [deadline timeIntervalSinceNow] > 0) {
        [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.05]];
    }

    if (!asyncCommDelegate->openFinished || asyncCommDelegate->openStatus != kIOReturnSuccess || channel == nil) {
        NSLog(@"[MacOSBluetoothConnector] RFCOMM open failed: finished=%d status=0x%x channel=%@", 
              asyncCommDelegate->openFinished, asyncCommDelegate->openStatus, channel);
        throw RecoverableException("Could not open the RFCOMM channel.", false);
    }

    {
        std::lock_guard<std::mutex> g(channelMtx);
        rfcommchannel = (void*)CFBridgingRetain(channel);
        rfcommDelegate = (void*)CFBridgingRetain(asyncCommDelegate);
    }
    protocolVersion = proto;
    running = true;
}

void MacOSBluetoothConnector::enqueueReceivedData(const unsigned char* data, size_t length)
{
    // A zero-length RFCOMM frame carries no message bytes; queuing it would make recv() return 0,
    // which BluetoothWrapper treats as a closed connection.
    if (length == 0) return;

    std::lock_guard<std::mutex> g(receiveDataMutex);
    receivedBytes.emplace_back(data, data + length);
    receivedBytesTotal += length;

    // Nothing drains the queue between command exchanges, so a flooding device would otherwise grow
    // it without bound. Drop the oldest chunks past the cap (never the newest one); the wrapper's
    // START/END marker scan resynchronizes on whatever survives.
    while (receivedBytesTotal > RECEIVE_BUFFER_CAP && receivedBytes.size() > 1) {
        receivedBytesTotal -= receivedBytes.front().size();
        receivedBytes.pop_front();
    }

    receiveDataConditionVariable.notify_one();
}

int MacOSBluetoothConnector::recv(char* buf, size_t length)
{
    // wait for newly received data, with a 1000ms responsive timeout so dropped links are quickly detected
    // and can be transparently recovered by higher layers without freezing the UI.
    std::unique_lock<std::mutex> g(receiveDataMutex);
    bool gotData = receiveDataConditionVariable.wait_for(g, std::chrono::milliseconds(1000),
        [this]{ return !receivedBytes.empty() || !running; });
    if (!running && receivedBytes.empty()) {
        throw RecoverableException("Bluetooth connection closed", false);
    }
    if (!gotData || receivedBytes.empty()) {
        throw RecoverableException("recv timed out", false);
    }

    // fill the buf with the new data
    std::vector<unsigned char> receivedVector = receivedBytes.front();
    receivedBytes.pop_front();
    receivedBytesTotal -= receivedVector.size();

    size_t lengthCopied = std::min(length, receivedVector.size());

    // copy the first amount of bytes
    std::memcpy(buf, receivedVector.data(), lengthCopied);

    // too much data, save it for next time
    if (receivedVector.size() > length){
        receivedVector.erase(receivedVector.begin(), receivedVector.begin() + lengthCopied);
        receivedBytes.push_front(receivedVector);
        receivedBytesTotal += receivedVector.size();
    }

#ifdef SHC_DEBUG_PROTOCOL
    _debugHexDump("recv", buf, lengthCopied);
#endif

    return (int)lengthCopied;
}

SonyProtocolVersion MacOSBluetoothConnector::getProtocolVersion() noexcept
{
    return protocolVersion;
}

std::vector<BluetoothDevice> MacOSBluetoothConnector::getConnectedDevices()
{
    // create the output vector
    std::vector<BluetoothDevice> res;
    // List every paired device, not just ones macOS reports as connected: [isConnected] returns NO for
    // headsets connected only for audio/BLE (e.g. Sony ULT WEAR), which hid them from the picker. connect()
    // opens the RFCOMM link on demand, so a paired-but-"disconnected" device still works.
    for (IOBluetoothDevice* device in [IOBluetoothDevice pairedDevices]) {
        if (![device addressString]) continue;
        BluetoothDevice dev;
        dev.mac = [[device addressString] UTF8String];
        dev.name = [device name] ? [[device name] UTF8String] : "Unknown Device";
        res.push_back(dev);
    }
    
    return res;
}

void MacOSBluetoothConnector::disconnect() noexcept
{
    // running=false must be stored under disconnectionMutex: connectToMac's untimed wait
    // would otherwise miss a notify racing its predicate check and never wake.
    {
        std::lock_guard<std::mutex> g(disconnectionMutex);
        running = false;
    }
    disconnectionConditionVariable.notify_all();
    receiveDataConditionVariable.notify_all();
    closeConnection();

    if (uthread.joinable()) {
        // The delegate only calls handleChannelClosed(), but retain this guard so future callbacks cannot
        // accidentally reintroduce a self-join termination.
        if (uthread.get_id() == std::this_thread::get_id()) {
            uthread.detach();
        } else {
            uthread.join();
        }
    }

    std::lock_guard<std::mutex> g(receiveDataMutex);
    receivedBytes.clear();
    receivedBytesTotal = 0;
}
void MacOSBluetoothConnector::closeConnection() {
    // Only one close path owns the channel and delegate pointers. A remote-close callback clears them first.
    IOBluetoothRFCOMMChannel *chan = nil;
    AsyncCommDelegate *del = nil;
    {
        std::lock_guard<std::mutex> g(channelMtx);
        if (rfcommchannel) {
            chan = (IOBluetoothRFCOMMChannel*)CFBridgingRelease(rfcommchannel);
            rfcommchannel = nullptr;
        }
        if (rfcommDelegate) {
            del = (AsyncCommDelegate*)CFBridgingRelease(rfcommDelegate);
            rfcommDelegate = nullptr;
        }
    }
    if (chan != nil) {
        [chan setDelegate: nil];
        // close the channel
        [chan closeChannel];
    }
}

void MacOSBluetoothConnector::handleChannelClosed() noexcept
{
    {
        std::lock_guard<std::mutex> g(channelMtx);
        if (rfcommchannel) {
            CFRelease(rfcommchannel);
            rfcommchannel = nullptr;
        }
        if (rfcommDelegate) {
            CFRelease(rfcommDelegate);
            rfcommDelegate = nullptr;
        }
    }
    // running=false must be stored under disconnectionMutex: connectToMac's untimed wait
    // would otherwise miss a notify racing its predicate check and never wake.
    {
        std::lock_guard<std::mutex> g(disconnectionMutex);
        running = false;
    }
    disconnectionConditionVariable.notify_all();
    receiveDataConditionVariable.notify_all();
}


bool MacOSBluetoothConnector::isConnected() noexcept
{
    if (!running)
        return false;
    std::lock_guard<std::mutex> g(channelMtx);
    IOBluetoothRFCOMMChannel *chan = (__bridge IOBluetoothRFCOMMChannel*)rfcommchannel;
    return chan != nil && chan.isOpen;
}
