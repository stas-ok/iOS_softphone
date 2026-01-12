//
//  WelcomeViewController.h
//  softphone
//
//  Created by Anton Shavarin on 26/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import "../Util/Extension/UIColor+UIColorExtension.h"

@interface WelcomeViewController : UIViewController

@property NSUInteger pageIndex;

@property (weak, nonatomic) IBOutlet UIImageView *mainImageView;
@property (weak, nonatomic) IBOutlet UIPageControl *mainPageControl;
@property (weak, nonatomic) IBOutlet UIButton *buttonNext;
@property (weak, nonatomic) IBOutlet UIButton *buttonSkip;
@property (weak, nonatomic) IBOutlet UITextView *descriptionTextView;

@end
