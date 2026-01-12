//
//  SecurityManager.m
//  softphone
//
//  Created by Anton Shavarin on 22/11/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SecurityManager.h"

@implementation SecurityManager

@synthesize entropy;

- (id)init {
    if (self = [super init]) {
        entropy = (unsigned char*) [@"xx0 IoLinker s4lT yy" cStringUsingEncoding:NSUnicodeStringEncoding];
    }
    return self;
}

- (void)dealloc {
    // Should never be called, but just here for clarity really.
}

- (BOOL) EncryptStream: (NSMutableData**) sInput Key: (NSString*) key
{
    *sInput = (NSMutableData*) [*sInput AES256EncryptWithKey:key];
    BOOL isDir = YES;
    
    if (*sInput) {
        return YES;
    }
    return NO;
    //    return [self AESforStream:sInput OutputStream:sOutput ToEncrypt:YES Key:key];
}

- (NSData*) DecryptStream: (NSData*) sInput Key: (NSString*) key
{
    NSData* result = [[NSData alloc] init];
    
    result = [sInput AES256DecryptWithKey:key];
    
    return result;
    
    //    return [self AESforStream:sInput OutputStream:sOutput ToEncrypt:NO Key:key];
}

- (BOOL) DecryptRefStream: (NSMutableData**) sInput Key: (NSString*) key
{
    *sInput = (NSMutableData*) [*sInput AES256DecryptWithKey:key];
    if (*sInput) {
        return YES;
    }
    return NO;
}

- (NSString*) generateEncrtyptionKeyFromUUID: (NSUUID*) uuid {
    return [self reverseString:[NSString stringWithFormat:@"%@", uuid]];
}

- (NSString*) reverseString: (NSString*) string {
    NSMutableString *reversedString = [[NSMutableString alloc] init];
    NSInteger charIndex = [string length];
    while (charIndex > 0) {
        charIndex--;
        NSRange subStrRange = NSMakeRange(charIndex, 1);
        [reversedString appendString:[string substringWithRange:subStrRange]];
    }
    
    return reversedString;
}


@end
