//
//  StyleApp.h
//  x-phone
//
//  Created by Stas Okunskiy on 31.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "../Util/Extension/UIColor+UIColorExtension.h"

@interface StyleApp : NSObject

+ (StyleApp *) intents;

+ (UIColor * ) CharcoalBlack60;
+ (UIColor * ) navigationColor;
+ (UIColor * ) greenColor;
+ (UIColor *) blueColor;
+ (UIColor * ) backgroundColor;
+ (UIColor * ) borderColor;
+ (UIColor * ) editControlColor;

+ (UIColor * ) redColorApp;
+ (UIColor * ) yellowColorApp;

+ (UIColor *) darkColor;
+ (UIColor *) backgroundBlackColor;

+ (UIColor *) welcomeColor;
+ (UIColor *) welcomeGradientColorLeft;
+ (UIColor *) welcomeGradientColorRight;

+ (UIColor *) defaultTextColor;
+ (UIColor *) secondaryTextColor;

@end
