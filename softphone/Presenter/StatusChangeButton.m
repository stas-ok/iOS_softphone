//
//  StatusChangeButton.m
//  softphone
//
//  Created by mikhailov on 05.12.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import "StatusChangeButton.h"
#import "AppDelegate.h"
#import "Show.h"

@implementation StatusChangeButton




- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
//        AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
//        [appDelegate.voip addStatusObserver:self];
             // [self layer].cornerRadius = 5.0f;

    }
    return self;
}

- (id) initWithCoder:(NSCoder *)aDecoder
{
  if( self = [super initWithCoder:aDecoder])
  {
   
      [AppDelegate.shared.voip addStatusObserver:self];
      [self addTarget:self action:@selector(onStatusChangeClick:) forControlEvents:UIControlEventTouchUpInside];
                             
  }
  return self;
}

- (IBAction) onStatusChangeClick:(id)sender
{
  [Show.share showStatusChange];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
  if (context == (__bridge void *)self)
  {
    if ( [keyPath isEqualToString:kStatusKeyPath] ){

             switch (AppDelegate.shared.voip.statusSip)
             {
                 case SipRegistrationOnline:
                     [self setImage:[UIImage imageNamed:@"StatusOnline"] forState:UIControlStateNormal];
                     break;
                 case SipRegistrationOffline:
                     [self setImage:[UIImage imageNamed:@"StatusOffline"] forState:UIControlStateNormal];
                     break;
                 case SipRegistrationTalking:
                     [self setImage:[UIImage imageNamed:@"StatusTalking"] forState:UIControlStateNormal];
                     break;
                 case SipRegistrationDND:
                     [self setImage:[UIImage imageNamed:@"StatusDnd"] forState:UIControlStateNormal];
                     break;
                     break;
                 default:
                     break;
             }
      
    }
  }
  else
  {
    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
  }
}


/**/
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
   // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    
    // Drawing code
    [self layer].cornerRadius = 5.0f;

}


@end
