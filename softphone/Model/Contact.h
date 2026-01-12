//
//  Contact.h
//  softphone
//
//  Created by Anton Shavarin on 22/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface Contact : NSObject

@property (nonatomic, retain) NSString* username;
@property (nonatomic, retain) NSString* password;
@property (nonatomic, retain) NSString* realm;
@property (nonatomic, retain) NSString* nonce;
@property (nonatomic, retain) NSString* uri;
@property (nonatomic, retain) NSString* response;
@property (nonatomic, retain) NSString* algorithm;
@property (nonatomic, retain) NSString* cnonce;
@property (nonatomic, retain) NSString* qop;
@property (nonatomic, retain) NSString* nc;
@property (nonatomic, retain) NSString* opaque;

@end
