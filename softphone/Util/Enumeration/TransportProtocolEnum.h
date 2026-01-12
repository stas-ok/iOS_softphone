//
//  TransportProtocolEnum.h
//  softphone
//
//  Created by Anton Shavarin on 30/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TransportProtocolEnum : NSObject

typedef enum { UDP, TCP, UDP_IPv6, TCP_IPv6} TransportProtocol;

+ (NSArray *)names;

@end
