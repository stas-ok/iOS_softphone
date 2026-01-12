//
//  NumberType.m
//  softphone
//
//  Created by mikhailov on 22.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import "NumberType.h"
#import "Vcard.h"
#import "Parsed.h"
//#import "RMPhoneFormat.h"


NSString * const kNumberTypeEntityName        = @"NumberType";

@implementation NumberType

@dynamic uri;
@dynamic contact;
@dynamic type;
@dynamic index;
@dynamic favorite;
@dynamic searchUri;
@dynamic update;
@dynamic schema;

- (NSString *) displayValue
{
  ParsedUri * parsed = [self.uri parseUri];
  if( !parsed) return self.uri;
  else
  {
    if( [self.type isEqualToString:kPhoneTypeInner])
    {
      return [parsed.username strippedDigits];
    }
    if( [[parsed scheme] isEqualToString: kSchemeTel])
    {
      return [Tools.shared phoneFormat:parsed.number];
    }
    else
    {
//      if( [[RMPhoneFormat instance] isPhoneNumberValid: parsed.username])
//      {
//        return [[RMPhoneFormat instance] format: parsed.username];
//      }
      /* AOR */
      return [parsed AOR];
    }
  }
    return @"";
}

@end
