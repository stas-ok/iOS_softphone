//
//  PropertiesHelper.m
//  softphone
//
//  Created by Anton Shavarin on 16/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "PropertiesHelper.h"

@implementation PropertiesHelper

+ (instancetype)sharedInstance
{
    static PropertiesHelper *sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [[PropertiesHelper alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedInstance;
}


- (NSArray *)allPropertyNamesFromClass:(NSObject *)object
{
    unsigned count;
    objc_property_t *properties = class_copyPropertyList([object class], &count);
    
    NSMutableArray *rv = [NSMutableArray array];
    
    unsigned i;
    for (i = 0; i < count; i++)
    {
        objc_property_t property = properties[i];
        NSString *name = [NSString stringWithUTF8String:property_getName(property)];
        [rv addObject:name];
    }
    
    free(properties);
    
    return rv;
}

@end
