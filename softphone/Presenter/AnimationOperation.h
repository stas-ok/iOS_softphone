//
//  AnimationOperation.h
//  softphone
//
//  Created by mikhailov on 14.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface AnimationOperation : NSOperation
- (id) initWithSemaphore: (dispatch_semaphore_t) semaphore;
#if __IPHONE_OS_VERSION_MAX_ALLOWED < 80000
@property (nonatomic, strong) NSString * name;
#endif
@property (nonatomic) dispatch_semaphore_t mySemaphore;
@property (atomic) BOOL complete;
@property (atomic) BOOL stopRunLoop;
@property (nonatomic, strong) NSThread * myThread;
@property (nonatomic, strong) NSDictionary * dictionary;
@property (nonatomic, copy  ) void (^animationBlock)(void) ;
-(void) onAnimationComplete;
@end
