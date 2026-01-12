//
//  ReceivedCall.h
//  softphone
//
//  Created by Anton Shavarin on 18/02/2019.
//  Copyright © 2019 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ReceivedCall : NSObject

@property NSString* callerName;
@property NSDate* callDate;

- (instancetype)initWithCallerName: (NSString*) callerName;
- (instancetype)initWithCallerName: (NSString*) callerName andDate: (NSDate*) date;

@end
