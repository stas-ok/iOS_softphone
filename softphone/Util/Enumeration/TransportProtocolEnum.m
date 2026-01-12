//
//  TransportProtocolEnum.m
//  softphone
//
//  Created by Anton Shavarin on 30/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "TransportProtocolEnum.h"

@implementation TransportProtocolEnum

+ (NSArray *)names
{
    static NSMutableArray * _names = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _names = [NSMutableArray arrayWithCapacity:4];
        [_names insertObject:@"UDP" atIndex:UDP];
        [_names insertObject:@"TCP" atIndex:TCP];
        [_names insertObject:@"UDP_IPv6" atIndex:UDP_IPv6];
        [_names insertObject:@"TCP_IPv6" atIndex:TCP_IPv6];
    });
    
    return _names;
}

@end
