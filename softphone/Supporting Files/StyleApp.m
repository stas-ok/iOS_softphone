//
//  StyleApp.m
//  x-phone
//
//  Created by Stas Okunskiy on 31.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import "StyleApp.h"

@implementation StyleApp

+ (StyleApp *) intents {
    static __strong id styleAppHelperInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once( &onceToken, ^{
        styleAppHelperInstance = [[StyleApp alloc] init];
    });
    return styleAppHelperInstance;
}

- (void) onApplicationWillTerminate: (NSNotification *) notification {
    // styleAppHelperInstance = nil;
}

+ (UIColor *) darkColor{
    return [UIColor colorWithRed:40.0f/255.0f green: 47.0f/255.0f blue:61.0f/255.0f alpha:0.9f];
}

+ (UIColor *) backgroundBlackColor{
    return [UIColor colorWithRed:16.0f/255.0f green: 24.0f/255.0f blue:40.0f/255.0f alpha:0.9f];
}

+ (UIColor * ) editControlColor {
    return [UIColor colorWithRed:109.0f/255.0f green: 114.0f/255.0f blue:124.0f/255.0f alpha:0.4f];
//     return [UIColor colorWithRed:97/255.0f green: 103/255.0f blue:114/255.0f alpha:1.0f];
}

+ (UIColor * ) CharcoalBlack60 {
    return [UIColor colorWithRed:16.0f/255.0f green: 24.0f/255.0f blue:40.0f/255.0f alpha:0.6f];
}

+ (UIColor * ) navigationColor
{
//    const float greyColorComponent = 248.0f / 255.0f;
//       return [UIColor colorWithRed:greyColorComponent green:greyColorComponent blue:greyColorComponent alpha:1.0f];
    return [UIColor colorWithRed:57/255.0f green: 65/255.0f blue:80/255.0f alpha:1.0f];
}


+ (UIColor * ) redColorApp{
    return [UIColor colorWithRed:255.0f/255.0f green: 79.0f/255.0f blue: 18.0f/255.0f alpha:1.0f];
}

+ (UIColor * ) yellowColorApp{
    return [UIColor colorWithRed:255.0f/255.0f green: 190.0f/255.0f blue: 18.0f/255.0f alpha:1.0f];
}

+ (UIColor * ) greenColor{
    return [UIColor colorWithRed:87.0f/255.0f green: 217.0f/255.0f blue: 183.0f/255.0f alpha:1.0f];
}

+ (UIColor *) blueColor {
    return [UIColor colorWithRed:101.0f/255.0f green: 184.0f/255.0f blue: 223.0f/255.0f alpha:1.0f];
}

+ (UIColor * ) backgroundColor
{
    const float greyColorComponent = 248.0f / 255.0f;
    return [UIColor colorWithRed:greyColorComponent green:greyColorComponent blue:greyColorComponent alpha:1.0f];
}

+ (UIColor * ) borderColor
{
    const float greyColorComponent = 191.0f / 255.0f;
    return [UIColor colorWithRed:greyColorComponent green:greyColorComponent blue:greyColorComponent alpha:0.3f];
}

+ (UIColor *)welcomeColor {
    return [UIColor colorWithHexString:@"#313948"];
}

+ (UIColor *)welcomeGradientColorLeft {
    return [UIColor colorWithHexString:@"#f09c18"];
}

+ (UIColor *)welcomeGradientColorRight {
    return [UIColor colorWithHexString:@"#ff503f"];
}

+ (UIColor *) defaultTextColor {
    return UIColor.whiteColor;
}

+ (UIColor *) secondaryTextColor {
    const float secondaryColorComponent = 210.0f / 255.0f;
    return [UIColor colorWithRed:secondaryColorComponent green:secondaryColorComponent blue:secondaryColorComponent alpha:1.0f];
}

- (id)init {
    self = [super init];
    if (self) {
        
        [[UISearchBar appearance] setBackgroundImage:[UIImage new]];
        [[UISearchBar appearance] setBackgroundColor:[StyleApp navigationColor]];
        
        [[UINavigationBar appearance] setBackgroundColor:[StyleApp navigationColor]];
        [[UINavigationBar appearance] setBackgroundImage:[UIImage new] forBarMetrics:UIBarMetricsDefault];
        
        [[UIBarButtonItem appearance] setTintColor:[StyleApp navigationColor]];
        
        
        
        
        if( [[[UIDevice currentDevice] systemVersion] floatValue] >= 7.0  ){
            //            [[MZFormSheetBackgroundWindow appearance] setBackgroundBlurEffect:YES];
            //            [[MZFormSheetBackgroundWindow appearance] setBlurRadius:5.0];
            //            [[MZFormSheetBackgroundWindow appearance] setBackgroundColor:[UIColor clearColor]];
            
            
            [[UIBarButtonItem appearance]  setTintColor:[UIColor whiteColor]];
            
            if( [UINavigationBar instancesRespondToSelector:@selector(barTintColor)]){
                [[UINavigationBar appearance] setBarTintColor:[StyleApp navigationColor]];
                [[UINavigationBar appearance] setBarStyle:UIBarStyleBlackOpaque];
                [[UINavigationBar appearance] setTintColor:[UIColor whiteColor]];
            }
            
            if( [UINavigationBar instancesRespondToSelector:@selector(shadowImage)]){
                [[UINavigationBar appearance] setShadowImage:[UIImage new]];
            }
            
            
            
            //            [[UIBarButtonItem appearance] setTitleTextAttributes:@{UITextAttributeTextColor: [UIColor whiteColor],
            //                                                                   UITextAttributeFont: [UIFont fontWithName:@"HelveticaNeue-Light" size:17.0f]}
            //                                                        forState:UIControlStateNormal];
            //            [[UISegmentedControl appearance] setTitleTextAttributes:@{UITextAttributeFont : [UIFont fontWithName:@"HelveticaNeue-Thin" size:13.0f]} forState:UIControlStateNormal];
        }
        
        // if( [[[UIDevice currentDevice] systemVersion] floatValue] >= 8.0){
        [[UINavigationBar appearance] setTranslucent: NO];
        //  }
        
        /* remove shadow */
        //  [[UITextView appearance] setFont:[UIFont fontWithName:@"HelveticaNeue-Thin" size:18.0f]];
        //        [self subscribeEvents];
        //        self.presentationQueue = [NSOperationQueue new];
        //        self.animationSemaphore = dispatch_semaphore_create(1);
        //        self.disableAnimation = NO;
        //        self.wantsProximityMonitoring = NO;
    }
    return self;
}

- (void) dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self removeObserver: self forKeyPath: @"wantsProximityMonitoring"];
}

@end
