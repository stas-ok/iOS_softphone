//
//  MessageType.m
//  softphone
//
//  Created by mikhailov on 22.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import "MessageType.h"
#import "ConversationType.h"

NSString * const kMessageTypeEntityName = @"MessageType";

NSString * const kDeliverStatusOk = @"DeliverStatusOk";
NSString * const kDeliverStatusFail = @"DeliverStatusFail";

@implementation MessageType

@dynamic date;
@dynamic deliverStatus;
@dynamic incoming;
@dynamic isNew;
@dynamic text;
@dynamic conversation;

@dynamic msgID;

//- (NSNumber *) msgID {
//    return @(+self.msgID.intValue);
//}

@end
