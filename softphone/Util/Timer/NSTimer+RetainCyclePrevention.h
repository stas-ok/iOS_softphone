//
//  NSTimer+RetainCyclePrevention.h
//  softphone
//
//  Created by mikhailov on 01.04.15.
//
//

#import <Foundation/Foundation.h>
/**
 *  Method that can be used in favor of `scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:` in case the target retains the timer instance. Using the aforementioned method would create a retain cycle in this case.
 */
@interface NSTimer (RetainCyclePrevention)

+ (NSTimer *)scheduledTimerWithTimeInterval:(NSTimeInterval)timeInterval
                                 weakTarget:(id)target
                                   selector:(SEL)selector
                                   userInfo:(id)userInfo
                                    repeats:(BOOL)yesOrNo;

@end

