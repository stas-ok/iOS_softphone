//
//  IndividualType.m
//  softphone
//
//  Created by mikhailov on 22.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import "IndividualType.h"
#import "GroupType.h"
#import "NumberType.h"


NSString * const kIndividualTypeEntityName    = @"IndividualType";
NSString * const kPhoneTypeInner = @"inner";
NSString * const kPhoneTypeHome = @"home";
NSString * const kPhoneTypeWork = @"work";
NSString * const kPhoneTypeCell = @"cell";
NSString * const kPhoneTypeSip = @"sip";
NSString * const kPhoneTypeFax = @"fax";
NSString * const kPhoneTypeVoice = @"voice";

@implementation IndividualType
@dynamic groups;
@dynamic recordID;
- (NSSet *) groupNames{
  NSMutableSet * set = [NSMutableSet new ];
  for( GroupType * group in self.groups ){
    for( NSString * type in group.categoryTypes){
      NSString * fullName = [NSString stringWithFormat:@"%@ > %@", NSLocalizedString(type, @"Human readable category"), group.fullName];
      [set addObject:fullName];
    }        
  }
  return set;
}

@end
