//
//  AuxiliaryTools.m
//  alle-ios
//
//  Created by Stas Okunskiy on 12.11.16.
//  Copyright © 2016 Stas Okunskiy. All rights reserved.
//

#import "Tools.h"
#import "AppDelegate.h"
#import <ifaddrs.h>
#import <arpa/inet.h>
#import <net/if.h>
#import <sys/utsname.h> // import it in your header or implementation file.

@implementation NSString (MD5)

- (NSString *)MD5String {
    const char *cstr = [self UTF8String];
    unsigned char result[16];
    CC_MD5(cstr, (int)strlen(cstr), result);
    
    return [NSString stringWithFormat:
            @"%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X%02X",
            result[0], result[1], result[2], result[3],
            result[4], result[5], result[6], result[7],
            result[8], result[9], result[10], result[11],
            result[12], result[13], result[14], result[15]
            ];  
}

@end

@implementation Tools

+ (Tools *)shared {
    
    static dispatch_once_t p = 0;
    __strong static id _sharedObject = nil;
    dispatch_once(&p, ^{
        _sharedObject = [[Tools alloc] init];
    });
    return _sharedObject;
}

- (instancetype)init {
    self = [super init];
    if (!self) {
        return nil;
    }
    
    [self performSelector:@selector(hasIp) withObject:nil afterDelay:1];
    return self;
}


- (NSString *) systemDeviceName {
    struct utsname systemInfo;
    uname(&systemInfo);
    
    XLog(@"system -> %@ ", [NSString stringWithCString:systemInfo.machine
                                              encoding:NSUTF8StringEncoding]);
    
    return [NSString stringWithCString:systemInfo.machine
                              encoding:NSUTF8StringEncoding];
}

- (NSString *) stringFromDeviceToken:(NSData *)deviceToken {
    NSUInteger length = deviceToken.length;
    if (length == 0) {
        return nil;
    }
    const unsigned char *buffer = deviceToken.bytes;
    NSMutableString *hexString  = [NSMutableString stringWithCapacity:(length * 2)];
    for (int i = 0; i < length; ++i) {
        [hexString appendFormat:@"%02x", buffer[i]];
    }
    return [hexString copy];
}

- (NSString *) dateFormat:(NSDate *)date{
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"dd MMM YYYY HH:mm:ss";
    NSString *string = [formatter stringFromDate:date];
    //NSLog(@"Date Current :- %@",string);
    return string;
}
- (void) hasIp{
    _ipArray = [NSMutableArray array];
    _ipDict = [self testGetIPAddressAll];
    _ipKey = [_ipDict allKeys];
    [_ipKey enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
        DDLogDebug(@"obj _ipKey -> %@ | ip ->  %@", obj, self->_ipDict[obj]);
        
//        if ([[Sip instance] getNetworkStatus] == 1) {
//            if ([obj isEqualToString:@"pdp_ip1/ipv4"]){
//                self->_ipv4 = self->_ipDict[obj];
//            }
//        }else if ([[Sip instance] getNetworkStatus] == 2){
//            if ([obj isEqualToString:@"en0/ipv4"]) {
//                self->_ipv4 = self->_ipDict[obj];
//            }
//        }
        [self->_ipArray addObject:self->_ipDict[obj]];
    }];
}

- (BOOL) checkIPV4{

    if (self.ipv4 == nil || [_ipv4 hasPrefix:@"169.254"]) {
        return NO;
    }else{
        return YES;
    }
}

- (NSDictionary *)testGetIPAddressAll{
    return [self getIPAddress:YES];
}

- (NSDictionary *)getIPAddress:(BOOL)preferIPv4
{
    
    
    NSDictionary *addresses = [self getIPAddressesAll];
    //    NSLog(@"addresses: %@", addresses);
    
    return addresses;
}

#define IOS_CELLULAR    @"pdp_ip0"
#define IOS_WIFI        @"en0"
#define IP_ADDR_IPv4    @"ipv4"
#define IP_ADDR_IPv6    @"ipv6"
- (NSDictionary *)getIPAddressesAll
{
    NSMutableDictionary *addresses = [NSMutableDictionary dictionaryWithCapacity:8];
    
    // retrieve the current interfaces - returns 0 on success
    struct ifaddrs *interfaces;
    
    if(!getifaddrs(&interfaces)) {
        // Loop through linked list of interfaces
        struct ifaddrs *interface;
        for(interface = interfaces; interface; interface = interface->ifa_next) {
            if(!(interface->ifa_flags & IFF_UP) || (interface->ifa_flags & IFF_LOOPBACK)) {
                continue; // deeply nested code harder to read
            }
            char addrBuf[INET6_ADDRSTRLEN];
            const struct sockaddr_in *addr = (const struct sockaddr_in*)interface->ifa_addr;
            NSString *key;
            if(addr && (addr->sin_family==AF_INET || addr->sin_family==AF_INET6)) {
                
                NSString *name = [NSString stringWithUTF8String:interface->ifa_name];
                
                if(addr->sin_family==AF_INET){
                    if(inet_ntop(addr->sin_family, &addr->sin_addr, addrBuf, sizeof(addrBuf))) {
                        key = [NSString stringWithFormat:@"%@/%@", name, IP_ADDR_IPv4];
                    }
                }else{
                    const struct sockaddr_in6 *addr6 = (const struct sockaddr_in6*)interface->ifa_addr;
                    if(inet_ntop(AF_INET6, &addr6->sin6_addr, addrBuf, INET6_ADDRSTRLEN)) {
                        key = [NSString stringWithFormat:@"%@/%@", name, IP_ADDR_IPv6];
                    }
                }
                addresses[key] = [NSString stringWithUTF8String:addrBuf];
            }
        }
        
        // Free memory
        freeifaddrs(interfaces);
    }
    return [addresses count] ? addresses : nil;
}

- (NSString *) getHostIp {
    NSString *ip = nil;
    const char * host = nil;
    NSString *hostname = [SettingsManager.sharedSettingsManager AccountSipDomain];//DataBase.share.accountSIP.hostname;
    if(hostname.length)
        host = [hostname UTF8String];
#if 0
            
            struct hostent *host_entry = gethostbyname(host);
            char *buff = "error";
            //if (AppDelegate.shared.getNetworkStatus != 0) {
                @try {
                    buff = inet_ntoa(*((struct in_addr *)host_entry->h_addr_list[0]));
                    ip = [NSString stringWithFormat:@"%s",buff];
                    DDLogDebug(@"host ip : %@",ip);
                }@catch (NSException * e) {
                    DDLogDebug(@"%@", [e name]);
                }
                @finally {
                    DDLogDebug(@" done ");
                }
                
               
//            }else{
//                DDLogDebug(@"host ip is %s", buff);
//            }
#else
            int i;
    struct hostent *h = NULL;
            struct in_addr **addr_list;
            struct in_addr addr;
            h = gethostbyname(host);
            if (h == NULL) { // do some error checking
                herror("get Host by name"); // herror(), NOT perror()
                // exit(1);
                return @"error";
            }
            
            // print information about this host:
            printf("Official name is: %s\n", h->h_name);
            printf("IP address: %s\n", inet_ntoa(*(struct in_addr*)h->h_addr));
            char *buff = inet_ntoa(*(struct in_addr*)h->h_addr);
            ip = [NSString stringWithFormat:@"%s",buff];
            printf("All addresses: ");
            addr_list = (struct in_addr **)h->h_addr_list;
            for(i = 0; addr_list[i] != NULL; i++) {
                printf("%s ", inet_ntoa(*addr_list[i]));
            }
            printf("\n");
            
            // get the host name of ip:
            if(ip){
                inet_aton(buff, &addr);
                h = gethostbyaddr(&addr, sizeof(addr), AF_INET);
                if (h == NULL) { // do some error checking
                    herror("get Host by name"); // herror(), NOT perror()
                    return ip;
                    // exit(1);
                }else{
                     DDLogDebug(@"Host name: %s\n", h->h_name);
                }
            }
#endif
 //       }
//    }
    return ip;
}

- (NSString *) getIPAddress {
    
    NSString *address = @"error";
    struct ifaddrs *interfaces = NULL;
    struct ifaddrs *temp_addr = NULL;
    int success = 0;
    // retrieve the current interfaces - returns 0 on success
    success = getifaddrs(&interfaces);
    if (success == 0) {
        // Loop through linked list of interfaces
        temp_addr = interfaces;
        while(temp_addr != NULL) {
            if(temp_addr->ifa_addr->sa_family == AF_INET) {
                // Check if interface is en0 which is the wifi connection on the iPhone
                if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"en0"]) {
                    // Get NSString from C String
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                }
            }
            temp_addr = temp_addr->ifa_next;
        }
        
        if ([address isEqualToString:@"error"]) {
            temp_addr = interfaces;
            while(temp_addr != NULL) {
                if(temp_addr->ifa_addr->sa_family == AF_INET) {
                    // Check if interface is en0 which is the wifi connection on the iPhone
                    if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"en1"]) {
                        // Get NSString from C String
                        address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                    }
                }
                temp_addr = temp_addr->ifa_next;
            }
        }
        
        if ([address isEqualToString:@"error"]) {
            temp_addr = interfaces;
            while(temp_addr != NULL) {
                if(temp_addr->ifa_addr->sa_family == AF_INET) {
                    // Check if interface is en0 which is the wifi connection on the iPhone
                    if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"pdp_ip0"]) {
                        // Get NSString from C String
                        address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                    }
                }
                temp_addr = temp_addr->ifa_next;
            }
        }
        
        if ([address isEqualToString:@"error"]) {
            temp_addr = interfaces;
            while(temp_addr != NULL) {
                if(temp_addr->ifa_addr->sa_family == AF_INET) {
                    // Check if interface is en0 which is the wifi connection on the iPhone
                    if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"pdp_ip1"]) {
                        // Get NSString from C String
                        address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                    }
                }
                temp_addr = temp_addr->ifa_next;
            }
        }
        
        
    }
    // Free memory
    freeifaddrs(interfaces);
    return address;
}


- (NSString *) getWifiIPAddress {
    
    NSString *address = @"error";
    struct ifaddrs *interfaces = NULL;
    struct ifaddrs *temp_addr = NULL;
    int success = 0;
    // retrieve the current interfaces - returns 0 on success
    success = getifaddrs(&interfaces);
    if (success == 0) {
        // Loop through linked list of interfaces
        temp_addr = interfaces;
        while(temp_addr != NULL) {
            if(temp_addr->ifa_addr->sa_family == AF_INET) {
                // Check if interface is en0 which is the wifi connection on the iPhone
                if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"en0"]) {
                    // Get NSString from C String
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                }
            }
            temp_addr = temp_addr->ifa_next;
        }
        
        if ([address isEqualToString:@"error"]) {
            temp_addr = interfaces;
            while(temp_addr != NULL) {
                if(temp_addr->ifa_addr->sa_family == AF_INET) {
                    // Check if interface is en0 which is the wifi connection on the iPhone
                    if([[NSString stringWithUTF8String:temp_addr->ifa_name] isEqualToString:@"en1"]) {
                        // Get NSString from C String
                        address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)temp_addr->ifa_addr)->sin_addr)];
                    }
                }
                temp_addr = temp_addr->ifa_next;
            }
        }
    }
    // Free memory
    freeifaddrs(interfaces);
    return address;
}

//static BOOL isMyVideosDown = NO;
//- (BOOL) isMyVideos {
//    return isMyVideosDown;
//}
//
//- (void) setIsMyVideos:(BOOL)videos {
////    if (videos) {
////        [[Endpoint sharedEndpoint] enableStrim];
////    }
//    isMyVideosDown = videos;
//}
//
//static BOOL isRunVideo = NO;
//- (BOOL) isRunVideo{
//    return isRunVideo;
//}
//- (void) setVideoRun:(BOOL)run{
//    isRunVideo = run;
//}
static BOOL isPlayConnect = YES;
- (BOOL) isPlayConnect {
   // DDLogDebug(@"\n\n Play Connect : %@ \n\n", isPlayConnect ? @"Yes":@"No");
    return isPlayConnect;
}

- (void) setPlayConnect:(BOOL)value {
    isPlayConnect = value;
  //  DDLogDebug(@"\n\n Set Play Connect is : %@ \n\n", isPlayConnect ? @"Yes":@"No");
}

static BOOL isBusy = NO;
- (BOOL) isBusy {
   // DDLogDebug(@"\n\n Contex is busy : %@ \n\n", isBusy ? @"Yes":@"No");
    return isBusy;
}

- (void) setBusy:(BOOL)value {
    isBusy = value;
   // DDLogDebug(@"\n\n Set busy is : %@ \n\n", isBusy ? @"Yes":@"No");
}

static BOOL changeDomain = NO;
- (BOOL) hasChangeDomain {
   // DDLogDebug(@"\n\n changeDomain : %@ \n\n", changeDomain ? @"Yes":@"No");
    return changeDomain;
}

- (void) setChangeDomain:(BOOL)value {
    changeDomain = value;
   // DDLogDebug(@"\n\n Set changeDomain is : %@ \n\n", changeDomain ? @"Yes":@"No");
}

/* From history */
static NSString * latticeUri = @"";
- (NSString *) latticeUri{
    return latticeUri;
}

- (void) setLatticeUri:(NSString *)uri {
    latticeUri = uri;
}


+ (NSData *)fileInDocumentFilePath:(NSString *)filePath {
    if (![filePath length]) {
        return nil;
    }
   
    NSString *path = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    
    if(filePath.length > 0 && [filePath hasPrefix:@"/"] == NO)
        path = [path stringByAppendingString:@"/"];
    
    path = [path stringByAppendingString:filePath];
    
    if([[NSFileManager defaultManager] fileExistsAtPath:path]){
        NSData *data = [NSData dataWithContentsOfFile:path];
        return data;
    }
    
    return nil;
}

+ (NSString *)fileInDocumentFilePathNow:(NSString *)filePath {
    NSString *path = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    
    if(filePath.length > 0 && [filePath hasPrefix:@"/"] == NO)
        path = [path stringByAppendingString:@"/"];
    
    path = [path stringByAppendingString:filePath];
    
    if([[NSFileManager defaultManager] fileExistsAtPath:path]){
        NSString *data = [NSString stringWithString:path];
        return data;
    }
    
    return nil;
}

+ (void)file:(NSData *)file toDocumentDirPath:(NSString *)fileDirPath {
    NSString *path = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString *filePath = [path stringByAppendingPathComponent:fileDirPath];
    [file writeToFile:filePath atomically:YES];
}

static UIView *viewPosition;
static CGRect framePosition;
#pragma mark - Help
- (CGRect) getFrame {
    return framePosition;
}

- (void) setPosition:(CGRect)frame {
    framePosition = frame;
}

- (UIView *) viewPosition{
    return viewPosition;
}

- (void) setViewPosition:(UIView *)view {
    viewPosition = view;
}

- (NSString *)generateUUID {
    CFUUIDRef theUUID = CFUUIDCreate(NULL);
    CFStringRef string = CFUUIDCreateString(NULL, theUUID);
    CFRelease(theUUID);
    NSString *uuid = (__bridge NSString *)string;
    return uuid;
}

- (NSString *) phoneFormat:(NSString *)phone{
    return [self phoneFormat:phone brackets:YES];
}

- (NSString *) phoneFormat:(NSString *)phone brackets:(BOOL)brackets{
    NSString *formatedPhoneNumber = nil;
    NSString *firstPart = nil;
    NSString *secondPart = nil;
    NSString *thirdPart = nil;
    NSString *fourthPart = nil;
    NSString *fivePart = nil;
    
    phone = [self scannerTel:phone];
    
    //    if ([phone hasPrefix:@"+"]) {
    //        phone = [phone substringWithRange:NSMakeRange(1, [phone length]-1)];
    //    }
    //    if (phone.length > 1) {
    //        NSString * one = [[phone substringToIndex:1] uppercaseString];
    //        if ([one isEqualToString:@"+"]){
    //            phone = [phone substringWithRange:NSMakeRange(1, [phone length]-1)];
    //        }
    //    }
    
    switch (phone.length) {
//        case 6:
//            firstPart = [phone substringWithRange:NSMakeRange(0, 1)];
//            secondPart = [phone substringWithRange:NSMakeRange(1, 3)];
//            thirdPart = [phone substringWithRange:NSMakeRange(4, 3)];
//
//            formatedPhoneNumber = brackets ?
//            [NSString stringWithFormat:@"%@ (%@) %@",firstPart, secondPart, thirdPart]:
//            [NSString stringWithFormat:@"%@ %@ %@",firstPart, secondPart, thirdPart];
//
//            break;
//        case 7:
//            firstPart = [phone substringWithRange:NSMakeRange(0, 1)];
//            secondPart = [phone substringWithRange:NSMakeRange(1, 3)];
//            thirdPart = [phone substringWithRange:NSMakeRange(4, 4)];
//
//            formatedPhoneNumber = brackets ?
//            [NSString stringWithFormat:@"%@ (%@) %@",firstPart, secondPart, thirdPart]:
//            [NSString stringWithFormat:@"%@ %@ %@",firstPart, secondPart, thirdPart];
//
//            break;
//        case 8:
//            firstPart = [phone substringWithRange:NSMakeRange(0, 1)];
//            secondPart = [phone substringWithRange:NSMakeRange(1, 3)];
//            thirdPart = [phone substringWithRange:NSMakeRange(4, 3)];
//            fourthPart = [phone substringWithRange:NSMakeRange(7, 2)];
//            formatedPhoneNumber =  brackets ?
//            [NSString stringWithFormat:@"%@ (%@) %@-%@",firstPart, secondPart, thirdPart, fourthPart]:
//            [NSString stringWithFormat:@"%@ %@ %@-%@", firstPart, secondPart, thirdPart, fourthPart];
//            break;
//        case 9:
//            firstPart = [phone substringWithRange:NSMakeRange(0, 1)];
//            secondPart = [phone substringWithRange:NSMakeRange(1, 3)];
//            thirdPart = [phone substringWithRange:NSMakeRange(4, 3)];
//            fourthPart = [phone substringWithRange:NSMakeRange(7, 2)];
//            fivePart = [phone substringWithRange:NSMakeRange(9, 1)];
//            formatedPhoneNumber =  brackets ?
//            [NSString stringWithFormat:@"%@ (%@) %@-%@-%@", firstPart, secondPart, thirdPart, fourthPart, fivePart]:
//            [NSString stringWithFormat:@"%@ %@ %@-%@-%@", firstPart, secondPart, thirdPart, fourthPart, fivePart];
//            break;
//
//        case 10:
//            firstPart = [phone substringWithRange:NSMakeRange(0, 3)];
//            secondPart = [phone substringWithRange:NSMakeRange(3, 3)];
//            thirdPart = [phone substringWithRange:NSMakeRange(6, 2)];
//            fourthPart = [phone substringWithRange:NSMakeRange(8, 2)];
//            formatedPhoneNumber = brackets ?
//            [NSString stringWithFormat:@"+7 (%@) %@-%@-%@",
//             firstPart, secondPart, thirdPart, fourthPart]:
//            [NSString stringWithFormat:@"+7 %@ %@-%@-%@",
//             firstPart, secondPart, thirdPart, fourthPart];
//            break;
            
        case 11:
            firstPart = [phone substringWithRange:NSMakeRange(0, 1)];
            secondPart = [phone substringWithRange:NSMakeRange(1, 3)];
            thirdPart = [phone substringWithRange:NSMakeRange(4, 3)];
            fourthPart = [phone substringWithRange:NSMakeRange(7, 2)];
            fivePart = [phone substringWithRange:NSMakeRange(9, 2)];
            formatedPhoneNumber =  brackets ?
            [NSString stringWithFormat:@"%@ (%@) %@-%@-%@",
             firstPart, secondPart, thirdPart, fourthPart,fivePart]:
            [NSString stringWithFormat:@"%@ %@ %@-%@-%@",
             firstPart, secondPart, thirdPart, fourthPart,fivePart];
            break;
        case 12:
            firstPart = [phone substringWithRange:NSMakeRange(0, 2)];
            secondPart = [phone substringWithRange:NSMakeRange(2, 3)];
            thirdPart = [phone substringWithRange:NSMakeRange(5, 3)];
            fourthPart = [phone substringWithRange:NSMakeRange(8, 2)];
            fivePart = [phone substringWithRange:NSMakeRange(10, 2)];
            formatedPhoneNumber =  brackets ?
            [NSString stringWithFormat:@"%@ (%@) %@-%@-%@",
             firstPart, secondPart, thirdPart, fourthPart,fivePart]:
            [NSString stringWithFormat:@"%@ %@ %@-%@-%@",
             firstPart, secondPart, thirdPart, fourthPart,fivePart];
            
            break;
        case 13:
            firstPart = [phone substringWithRange:NSMakeRange(0, 3)];
            secondPart = [phone substringWithRange:NSMakeRange(3, 3)];
            thirdPart = [phone substringWithRange:NSMakeRange(6, 3)];
            fourthPart = [phone substringWithRange:NSMakeRange(8, 2)];
            fivePart = [phone substringWithRange:NSMakeRange(10, 2)];
            formatedPhoneNumber = [NSString stringWithFormat:@"%@ %@ %@-%@-%@",
                                   firstPart, secondPart, thirdPart, fourthPart,fivePart];
            break;
        default:
            formatedPhoneNumber = phone;//[phone hasPrefix:@"7"]?[NSString stringWithFormat:@"+%@",phone]:phone ;
            break;
    }
    
    return formatedPhoneNumber;
}

- (NSString *) scannerTel:(NSString *)phone {
    
    phone = [self getName:phone];
    
    phone = [phone stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    NSString *originalString = phone ;
    NSMutableString *strippedString = [NSMutableString stringWithCapacity:originalString.length];
    
    NSScanner *scanner = [NSScanner scannerWithString:originalString];
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"0123456789*#"];
    
    while ([scanner isAtEnd] == NO) {
        NSString *buffer;
        if ([scanner scanCharactersFromSet:numbers intoString:&buffer]){
            [strippedString appendString:buffer];
        }else{
            [scanner setScanLocation:([scanner scanLocation] + 1)];
        }
    }
    
    
    
    NSString *sPhone = nil;
    
    if ([strippedString hasPrefix:@"7"] && strippedString.length >= 10) {
        sPhone = [NSString stringWithFormat:@"+%@", strippedString];
    }else{
        sPhone = strippedString;
    }
    
    return sPhone;
}

- (NSString*) getNameWithoutPrefix:(NSString *)uri {
    return [self getName:uri];
}

- (NSString *) getName:(NSString *)uri{
    NSArray *array = [uri componentsSeparatedByString:@"@"];
    NSString *name = [array firstObject];
    if ([name hasPrefix:@"sip:"]) {
        name = [name  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
    }
    
    if ([name hasPrefix:@"tel:"]) {
        name = [name  stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
    }
    
    return name;
}


- (NSString *) scannerPhone:(NSString *)phone {
    
    phone = [self getName:phone];
    
    phone = [phone stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    NSString *originalString = phone ;
    NSMutableString *strippedString = [NSMutableString stringWithCapacity:originalString.length];
    
    NSScanner *scanner = [NSScanner scannerWithString:originalString];
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"+0123456789*#"];
    
    while ([scanner isAtEnd] == NO) {
        NSString *buffer;
        if ([scanner scanCharactersFromSet:numbers intoString:&buffer]){
            [strippedString appendString:buffer];
        }else{
            [scanner setScanLocation:([scanner scanLocation] + 1)];
        }
    }
    NSString *sPhone = strippedString;
    
    if ([sPhone length]>1) {
        NSString * one = [[sPhone substringToIndex:1] uppercaseString];
        if ([one isEqualToString:@"+"]){
            sPhone = [sPhone substringWithRange:NSMakeRange(1, [sPhone length]-1)];
        }
    }
    
    
    if (sPhone.length==11) {
        NSString * first = [[sPhone substringToIndex:1] uppercaseString];
        if ([first isEqualToString:@"8"] || [first isEqualToString:@"7"]) {
            sPhone = [sPhone substringWithRange:NSMakeRange(1, [sPhone length]-1)];
        }
    }
    
    return sPhone;
}

- (NSString *) removeUnnecessary:(NSString *)val {
   val = [val stringByReplacingOccurrencesOfString:@" " withString:@""];
    
    NSString *originalString = val ;
    NSMutableString *strippedString = [NSMutableString stringWithCapacity:originalString.length];
    
    NSScanner *scanner = [NSScanner scannerWithString:originalString];
    NSCharacterSet *numbers = [NSCharacterSet characterSetWithCharactersInString:@"+0123456789*#"];
    
    while ([scanner isAtEnd] == NO) {
        NSString *buffer;
        if ([scanner scanCharactersFromSet:numbers intoString:&buffer]){
            [strippedString appendString:buffer];
        }else{
            [scanner setScanLocation:([scanner scanLocation] + 1)];
        }
    }
    
   return strippedString;
}



- (NSString *) getModel {
    if ([[UIDevice currentDevice] respondsToSelector:@selector(model)]) {
        NSString *model = [[UIDevice currentDevice] model] ;
        return model;
    }
    return @"";
}

- (NSString *) getDevice {
    if ([[UIDevice currentDevice] respondsToSelector:@selector(localizedModel)]) {
        NSString *device = [[UIDevice currentDevice] localizedModel] ;
        return device;
    }
    return @"";
}

- (NSString *) getNameDevice {
    if ([[UIDevice currentDevice] respondsToSelector:@selector(name)]) {
        NSString *nameDevice = [[UIDevice currentDevice] name] ;
        return nameDevice;
    }
    return @"";
}

- (UIImage *)imageWithImage:(UIImage *)image scaledToSize:(CGSize)newSize {
    
    // DDLogDebug(@"\n\n  %@ \n \n ", NSStringFromSelector(_cmd));
    
    //UIGraphicsBeginImageContext(newSize);
    // In next line, pass 0.0 to use the current device's pixel scaling factor (and thus account for Retina resolution).
    // Pass 1.0 to force exact pixel size.
    UIGraphicsBeginImageContextWithOptions(newSize, NO, 0.0);
    [image drawInRect:CGRectMake(0, 0, newSize.width, newSize.height)];
    
    UIImage *newImage = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return newImage;
}

- (NSString *)dateFromContactToString:(NSDate *)date {
    NSDateFormatter *dateFormatter = [NSDateFormatter new];
    [dateFormatter setDateFormat:@"dd"];
    NSString *formatedDateString = [dateFormatter stringFromDate:date];
    return formatedDateString;
}

- (NSString *)dateFromString:(NSDate *)date {
    NSDateFormatter *dateFormatter = [NSDateFormatter new];
    [dateFormatter setDateFormat:@"dd.MM.yyyy"];
    NSString *formatedDateString = [dateFormatter stringFromDate:date];
    return formatedDateString;
}

- (UIImage *) bagImage:(CGSize)newSize {
    UIImage *background = nil;
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    if ([def boolForKey:@"isNotBackgroundDefaults"]) {
        DDLogDebug(@"\n\n NO isBackgroundDefaults \n\n");
        NSData *dataImage = [Tools fileInDocumentFilePath:@"CastomBackground"];
       // background = ;
        background = [self blurredImageWithImage:[UIImage imageWithData:dataImage]];
    }else{
        if (is_iPad)
            background = [UIImage imageNamed:@"BackgroundImageIpad"];
        else
            background = [UIImage imageNamed:@"BackgroundImageIphone"];
        
        background = [self imageWithImage:background scaledToSize:newSize];
    }
       return  background;
}

- (UIImage *)blurredImageWithImage:(UIImage *)sourceImage{
    
    //  Create our blurred image
    CIContext *context = [CIContext contextWithOptions:nil];
    CIImage *inputImage = [CIImage imageWithCGImage:sourceImage.CGImage];
    
    //  Setting up Gaussian Blur
    CIFilter *filter = [CIFilter filterWithName:@"CIGaussianBlur"];
    [filter setValue:inputImage forKey:kCIInputImageKey];
    [filter setValue:[NSNumber numberWithFloat: 25.0f] forKey:@"inputRadius"];
    CIImage *result = [filter valueForKey:kCIOutputImageKey];
    
    /*  CIGaussianBlur has a tendency to shrink the image a little, this ensures it matches
     *  up exactly to the bounds of our original image */
    CGImageRef cgImage = [context createCGImage:result fromRect:[inputImage extent]];
    
    UIImage *retVal = [UIImage imageWithCGImage:cgImage];
    return retVal;
}

- (void) showAlert:(NSString *)message inViewController:(UIViewController *)controller{
    [self showAlert:message withTitle:NSLocalizedString(@"Warning", @"Warning") buttons:@[@"Ok"] inViewController:controller];
}

- (void) showAlert:(NSString *)message withTitle:(NSString *)title buttons:(NSArray *)buttons inViewController:(UIViewController *)controller {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:title
                                                                   message:message
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
    for (int i = 0; i < buttons.count; i++) {
        UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:[buttons objectAtIndex:i] style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",alert.actions ,alert.keyCommands);

                                                              }];
        
        [alert addAction:defaultAction];
    }
    
    
    
    [AppDelegate.shared.window.rootViewController presentViewController:alert animated:YES completion:^{
        DDLogDebug(@"\n\n Completion show alert \n\n");
    }];
}

- (enum modelDevice) isiPhone{
    CGSize result = [[UIScreen mainScreen] bounds].size;
    DDLogInfo(@"result.height : %f", result.height);
    if(result.height == 480){
        // iPhone Classic
        DDLogInfo(@"iPhone Classic : %f", result.height);
        return iPhone4;
    }else if(result.height == 568){
        // iPhone 5
        DDLogInfo(@"iPhone 5 : %f", result.height);
        return iPhone5;
    }else if(result.height == 667){
        // iPhone 6
        DDLogInfo(@"iPhone 6 : %f", result.height);
        return iPhone6;
    }else if(result.height == 736){
        // iPhone 6
        DDLogInfo(@"iPhone 6+ : %f", result.height);
        return iPhone6_1;
    }else if(result.height == 812){
        // iPhone X
        DDLogInfo(@"iPhone X || 11 : %f", result.height);
        return iPhoneX;
    }else if(result.height == 896){
        // iPhone X_1
        DDLogInfo(@"iPhone X + ||  : %f", result.height);
        return iPhoneX_1;
    }else{
        DDLogInfo(@"iPad : %f", result.height);
        return iPad;
    }
}
@end
