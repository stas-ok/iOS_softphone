//
//  WeakTimerTarget.m
//  softphone
//
//  Created by mikhailov on 01.04.15.
//
//
#import <UIKit/UIKit.h>
#import "WeakTimerTarget.h"

@interface WeakTimerTarget()
{
  __weak id _target;
  SEL _selector;
}
@end

@implementation WeakTimerTarget


#pragma mark - Initialization

- (instancetype)initWithTarget:(id)target selector:(SEL)selector {
  if (self = [super init]) {
    _target = target;
    _selector = selector;
  }
  
  return self;
}

- (id)init {
  return [self initWithTarget:nil selector:nil];
}

#pragma mark - WeakTimerTarget

- (void)timerDidFire:(NSTimer *)timer {
  if (_target) {
    // `performSelector:` would generate a potential leak warning (http://stackoverflow.com/a/7073761/503916)
    
    if( [_target respondsToSelector: _selector])
    {
      //[self.target performSelector: self.selector withObject: timer];
      [[UIApplication sharedApplication] sendAction: _selector to: _target from: timer forEvent: nil];
    }

  }
  else {
    [timer invalidate];
  }
}@end
