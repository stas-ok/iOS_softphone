//
//  AccountModel.m
//  softphone
//
//  Created by Anton Shavarin on 27/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AccountModel.h"

@implementation AccountModel

@synthesize domain, login, password, sipPort, sipExpiry, sipTransport;

- (BOOL)isEqual:(id)object {
    if ([object isKindOfClass:[AccountModel class]]) {
        AccountModel* modelToCheck = (AccountModel*) object;
        
        if ([modelToCheck.domain isEqualToString:self.domain] && [modelToCheck.login isEqualToString:self.login] && [modelToCheck.password isEqualToString:self.password] && [modelToCheck.sipPort isEqualToString:self.sipPort] && [modelToCheck.sipExpiry isEqualToString:self.sipExpiry] && [modelToCheck.sipTransport isEqualToString:self.sipTransport]) {
            return YES;
        }
        else {
            return NO;
        }
    }
    else {
        return [super isEqual:object];
    }
}

@end
