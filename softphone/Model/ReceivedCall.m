//
//  ReceivedCall.m
//  softphone
//
//  Created by Anton Shavarin on 18/02/2019.
//  Copyright © 2019 Firma «Svetets LTD». All rights reserved.
//

#import "ReceivedCall.h"

@implementation ReceivedCall

@synthesize callerName;
@synthesize callDate;

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.callerName = @"";
        self.callDate = [NSDate date];
    }
    return self;
}

- (instancetype) initWithCallerName: (NSString*) callerName
{
    self = [super init];
    if (self) {
        self.callerName = callerName;
        self.callDate = [NSDate date];
    }
    return self;
}

- (instancetype) initWithCallerName: (NSString*) callerName andDate: (NSDate*) date
{
    self = [super init];
    if (self) {
        self.callerName = callerName;
        self.callDate = date;
    }
    return self;
}

@end
