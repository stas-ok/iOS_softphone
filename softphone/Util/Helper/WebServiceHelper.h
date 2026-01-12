//
//  WebServiceHelper.h
//  softphone
//
//  Created by Anton Shavarin on 22/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface WebServiceHelper : NSObject

+ (instancetype)sharedHelper;

- (NSString*) generateAuthSessionRequestFromContact: (Contact*) contact;
- (NSString*) getUrlDomainFromString: (NSString*) urlString;

@end
