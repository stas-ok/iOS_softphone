//
//  NSTimer+RetainCyclePrevention.m
//  softphone
//
//  Created by mikhailov on 01.04.15.
//
//

#import "NSTimer+RetainCyclePrevention.h"
#import "WeakTimerTarget.h"

@implementation NSTimer (RetainCyclePrevention)

+ (NSTimer *)scheduledTimerWithTimeInterval:(NSTimeInterval)timeInterval
                                 weakTarget:(id)target
                                   selector:(SEL)selector
                                   userInfo:(id)userInfo
                                    repeats:(BOOL)yesOrNo {
  return [self scheduledTimerWithTimeInterval:timeInterval
                                       target:[[WeakTimerTarget alloc] initWithTarget:target selector:selector]
                                     selector:@selector(timerDidFire:)
                                     userInfo:userInfo
                                      repeats:yesOrNo];
}

@end