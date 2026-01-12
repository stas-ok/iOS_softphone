//
//  DBHelper.h
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>

@interface DBHelper : NSObject

+ (DBHelper*) sharedHelper;

- (NSPredicate *) predicateFavoriteVcards;
- (NSPredicate *) predicateVcardsForCategory: (NSString *) category;
- (NSPredicate *) predicateFilteredNumbers: (NSString *) searchString;
- (NSPredicate *) predicateFilteredVcards:(NSString *)searchString;
- (NSPredicate *) predicateFilteredVcards: (NSString *) searchString forCategory:(NSString *)category;
- (NSPredicate *) predicateFilteredFavoriteVcards: (NSString *) searchString;

@end
