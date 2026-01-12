//
//  UIColor+UIColorExtension.h
//  softphone
//
//  Created by Anton Shavarin on 26/09/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIColor (UIColorExtension)

+ (UIColor *)colorWithHex:(long)col;
+ (UIColor *)colorWithHexString:(NSString *)str;

@end
