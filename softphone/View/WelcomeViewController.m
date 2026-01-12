//
//  WelcomeViewController.m
//  softphone
//
//  Created by Anton Shavarin on 26/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "WelcomeViewController.h"

@interface WelcomeViewController ()

@end

@implementation WelcomeViewController

@synthesize pageIndex;

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self presetLocalisation];
    [self setButtonGradient:self.buttonSkip];
    [self.buttonSkip setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    
    [self.buttonNext setTitleColor:StyleApp.welcomeColor forState:UIControlStateNormal];
    
    // shape
    self.buttonSkip.layer.cornerRadius = 15;
    self.buttonSkip.layer.borderWidth = 0.0;
    self.buttonSkip.clipsToBounds = YES;
    
    self.buttonNext.layer.cornerRadius = 15;
    self.buttonNext.layer.borderWidth = 2.0;
    self.buttonNext.layer.borderColor = StyleApp.welcomeColor.CGColor;
    self.buttonNext.clipsToBounds = YES;
}

///////////////////////////////
// Localisation is set here //
/////////////////////////////
- (void) presetLocalisation {
    [self.buttonSkip setTitle:NSLocalizedString(@"Skip", @"Skip") forState:UIControlStateNormal];
    [self.buttonNext setTitle:NSLocalizedString(@"Next", @"Next") forState:UIControlStateNormal];
}

- (void) setButtonGradient: (UIButton*) button {
    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
    gradientLayer.frame = button.layer.bounds;
    
    gradientLayer.colors = [NSArray arrayWithObjects:
                            (id)StyleApp.welcomeGradientColorLeft.CGColor,
                            (id)StyleApp.welcomeGradientColorRight.CGColor,
                            nil];
    
    gradientLayer.startPoint = CGPointMake(0.0, 0.5);
    gradientLayer.endPoint = CGPointMake(1.0, 0.5);
    
    gradientLayer.cornerRadius = button.layer.cornerRadius;
    [button.layer addSublayer:gradientLayer];
    
    self.mainPageControl.pageIndicatorTintColor = UIColor.lightGrayColor;
    self.mainPageControl.currentPageIndicatorTintColor = StyleApp.welcomeColor;
}

/*
 #pragma mark - Navigation
 
 // In a storyboard-based application, you will often want to do a little preparation before navigation
 - (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
 // Get the new view controller using [segue destinationViewController].
 // Pass the selected object to the new view controller.
 }
 */

@end
