//
//  AnimationOperation.m
//  softphone
//
//  Created by mikhailov on 14.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import "AnimationOperation.h"


@implementation AnimationOperation
@synthesize complete;
@synthesize stopRunLoop;
@synthesize myThread;
@synthesize mySemaphore;
@synthesize animationBlock;
@synthesize name;

- (id) initWithSemaphore: (dispatch_semaphore_t) semaphore
{
  self = [self init];
  if(self)
  {
    self.mySemaphore = semaphore;
  }
  return self;
}
- (id)init
{
  self = [super init];
  if (self) {
    self.complete = NO;
    self.stopRunLoop = NO;
  }
  return self;
}
-(void) main
{
  self.myThread = [NSThread currentThread];
  NSRunLoop * runLoop = [NSRunLoop currentRunLoop];
  [runLoop addPort:[NSMachPort port] forMode:NSDefaultRunLoopMode];
  
  dispatch_semaphore_wait(self.mySemaphore, DISPATCH_TIME_FOREVER);
  
  /*if(self.name)
    DDLogDebug(@"Animation Executing %@", self.name);*/
  
  if(self.animationBlock)
  {
    dispatch_async(dispatch_get_main_queue(), self.animationBlock );
  }
  
  // just wait for operation to complete
  while( self.stopRunLoop==NO && [runLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate distantFuture]]);

  
  /*if(self.name)
    DDLogDebug(@"Animation complete %@", self.name);*/
  
  //do finalization
  dispatch_semaphore_signal(self.mySemaphore);
  self.complete = YES;  
}
-(void) internalComplete
{
  self.stopRunLoop = YES;
}
-(void) onAnimationComplete
{
  NSAssert( self.myThread, @"thread must be started");
  [self performSelector:@selector(internalComplete) onThread:self.myThread withObject:nil waitUntilDone:YES];
}
-(BOOL) isFinished
{
  return complete;
}
@end
