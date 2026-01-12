//
//  PropertiesHelper.h
//  softphone
//
//  Created by Anton Shavarin on 16/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <objc/runtime.h>

@interface PropertiesHelper : NSObject

+ (instancetype)sharedInstance;

- (NSArray *)allPropertyNamesFromClass: (NSObject*) object;

@end
