//
//  AccountModel.h
//  softphone
//
//  Created by Anton Shavarin on 27/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface AccountModel : NSObject

@property NSString* login;
@property NSString* domain;
@property NSString* password;
@property NSString* sipPort;
@property NSString* sipExpiry;
@property NSString* sipTransport;

- (BOOL)isEqual:(id)object;

@end
