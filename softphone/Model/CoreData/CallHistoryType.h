//
//  CallHistoryType.h
//  softphone
//
//  Created by mikhailov on 16.12.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>


extern NSString * const kCallHistoryTypeEntityName;

@interface CallHistoryType : NSManagedObject

@property (nonatomic, retain) NSString * schema;
@property (nonatomic, retain) NSNumber * show;
@property (nonatomic, retain) NSString * latticeUri;
@property (nonatomic, retain) NSString * type;
@property (nonatomic, retain) NSString * uri;
@property (nonatomic, retain) NSDate * time;
@property (nonatomic, retain) NSNumber * duration;

@end
