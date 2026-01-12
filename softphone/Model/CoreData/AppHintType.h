//
//  AppHintType.h
//  softphone
//
//  Created by mikhailov on 11.09.15.
//  Copyright (c) 2015 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

extern NSString * const kAppHintTypeName;
@interface AppHintType : NSManagedObject

@property (nonatomic, retain) NSString * text;
@property (nonatomic, retain) NSString * image;
@property (nonatomic, retain) NSNumber * hidden;
@property (nonatomic, retain) NSNumber * version;
@end
