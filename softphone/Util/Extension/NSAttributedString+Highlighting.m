//
//  NSAttributedString+Highlighting.m
//  softphone
//
//  Created by mikhailov on 24.01.14.
//  Copyright (c) 2014 integrit. All rights reserved.
//

#import "NSAttributedString+Highlighting.h"

@implementation NSAttributedString (Highlighting)

+ (UIFont * ) boldFontFromFont: (UIFont *) font
{
  NSString * familyName = [font familyName];
  NSArray * fontNames = [UIFont fontNamesForFamilyName: familyName];
  for( NSString * fontName in fontNames )
  {
    NSRange boldRange = [fontName rangeOfString:@"bold" options:NSCaseInsensitiveSearch];
    NSRange italicRange = [fontName rangeOfString:@"italic" options:NSCaseInsensitiveSearch];
    NSRange condensedRange = [fontName rangeOfString:@"condensed" options:NSCaseInsensitiveSearch];
    if( boldRange.location != NSNotFound &&
        italicRange.location == NSNotFound &&
        condensedRange.location == NSNotFound)
    {
      return [UIFont fontWithName: fontName size: font.pointSize];
    }
  }
  return font;
}

+ (NSAttributedString *) higlightFirstWordInString: (NSString *) string withFont: (UIFont *) font
{
  NSArray * words = [string componentsSeparatedByString:@" "];
  NSMutableAttributedString * attrString = [[NSMutableAttributedString alloc] initWithString: string ];
  [attrString beginEditing];
  NSRange fullRange  = { 0, [string length] };
  [attrString addAttribute: UITextAttributeFont
                     value: font
                     range: fullRange ];

  NSString * first = [words firstObject];
  NSRange matchingRange = [string rangeOfString: first options: NSLiteralSearch];
  [attrString addAttribute: UITextAttributeFont
                     value: [NSAttributedString boldFontFromFont: font ]
                     range: matchingRange];
  [attrString endEditing];
  return attrString;
}


@end
