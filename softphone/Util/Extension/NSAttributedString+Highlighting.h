//
//  NSAttributedString+Highlighting.h
//  softphone
//
//  Created by mikhailov on 24.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

@interface NSAttributedString (Highlighting)
+ (NSAttributedString *) higlightFirstWordInString: (NSString *) string withFont: (UIFont *) font;
@end
