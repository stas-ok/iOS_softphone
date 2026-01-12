//
//  SecurityManager.h
//  softphone
//
//  Created by Anton Shavarin on 22/11/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CommonCrypto/CommonCryptor.h>
#import "CryptoUtil.h"

NS_ASSUME_NONNULL_BEGIN

@interface SecurityManager : NSObject

@property uint8_t* entropy;
//@property AESCrypt* aes;

- (id) init;

//+ (id)sharedManager;

- (BOOL) EncryptStream: (NSMutableData**) sInput Key: (NSString*) key;
- (NSData*) DecryptStream: (NSData*) sInput Key: (NSString*) key;
- (BOOL) DecryptRefStream: (NSMutableData**) sInput Key: (NSString*) key;
- (NSString*) generateEncrtyptionKeyFromUUID: (NSUUID*) uuid;

@end

NS_ASSUME_NONNULL_END
