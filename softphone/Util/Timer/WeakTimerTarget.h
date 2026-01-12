//
//  WeakTimerTarget.h
//  softphone
//
//  Created by mikhailov on 01.04.15.
//
//

#import <Foundation/Foundation.h>

@interface WeakTimerTarget : NSObject
- (instancetype)initWithTarget:(id)target selector:(SEL)selector;
- (void)timerDidFire:(NSTimer *)timer;
@end
