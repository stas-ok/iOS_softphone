//
//  ContactAdapter.h
//  softphone
//
//  Created by Anton Shavarin on 22/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ContactAdapter : NSObject

+ (instancetype)sharedAdapter;

- (Contact*) createContactFromDictionary: (NSDictionary*) dictionary;
- (NSMutableArray*) getSortedTelephoneNumbers: (IndividualType*) vcard;

@end
