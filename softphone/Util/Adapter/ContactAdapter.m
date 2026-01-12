//
//  ContactAdapter.m
//  softphone
//
//  Created by Anton Shavarin on 22/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "ContactAdapter.h"

@implementation ContactAdapter

+ (instancetype)sharedAdapter {
    static ContactAdapter *sharedAdapter = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedAdapter = [[ContactAdapter alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedAdapter;
}

- (Contact*) createContactFromDictionary: (NSDictionary*) dictionary {
    
    NSString* __block uName;
    NSString* __block password;
    NSString* __block sidAdress;
    
    dispatch_sync(dispatch_get_main_queue(), ^{
        uName =  [SettingsManager.sharedSettingsManager AccountSipLogin];
        password = [SettingsManager.sharedSettingsManager AccountSipPassword];
        sidAdress = [NSString stringWithFormat:@"sip:%@@%@",
                     [SettingsManager.sharedSettingsManager AccountSipLogin],
                     [SettingsManager.sharedSettingsManager AccountSipDomain]];
    });
    
    Contact* contact = [[Contact alloc] init];
    contact.username = uName;
    contact.password = password;
    contact.realm = dictionary[@"realm"];
    contact.nonce = dictionary[@"nonce"];
    contact.uri = sidAdress;
    contact.response = dictionary[@"response"];
    contact.algorithm = @"MD5";
    contact.cnonce = dictionary[@"cnonce"];
    contact.qop = dictionary[@"qop"];
    contact.nc = dictionary[@"nc"];
    contact.opaque = dictionary[@"opaque"] ? @"":@"";
    
    return contact;
}

- (NSMutableArray*) getSortedTelephoneNumbers:(IndividualType *)vcard {
    
    NSArray* allObjectsArray = [vcard.tels allObjects];
    NSMutableArray* resultArray = [[NSMutableArray alloc] init];
    // remove duplicates, if any
    NSMutableSet *seenObjects = [NSMutableSet set];
    NSPredicate *dupPred = [NSPredicate predicateWithBlock: ^BOOL(id obj, NSDictionary *bind) {
        NumberType *number = (NumberType*)obj;
        BOOL seen = [seenObjects containsObject:number.uri];
        if (!seen) {
            [seenObjects addObject:number.uri];
        }
        return !seen;
    }];
    
    NSArray* tempArray = [allObjectsArray filteredArrayUsingPredicate:dupPred];
    
    // sort. Inner first
    for (NumberType* number in tempArray) {
        if ([number.type isEqualToString:@"inner"]) {
            [resultArray addObject:number];
        }
    }
    
    // rest second
    for (NumberType* number in tempArray) {
        if (![number.type isEqualToString:@"inner"] && ![number.type isEqualToString:@"sip"]) {
            [resultArray addObject:number];
        }
    }
    
    // sip last
    for (NumberType* number in tempArray) {
        if ([number.type isEqualToString:@"sip"]) {
            [resultArray addObject:number];
        }
    }
    
    return resultArray;
}

@end
