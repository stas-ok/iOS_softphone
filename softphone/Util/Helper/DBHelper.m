//
//  DBHelper.m
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "DBHelper.h"

@implementation DBHelper

+ (DBHelper*) sharedHelper {
    static DBHelper *sharedHelper = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedHelper = [[DBHelper alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedHelper;
}

- (NSPredicate *) predicateFavoriteVcards
{
    return [NSPredicate predicateWithFormat:@"favorite==YES"];
}
- (NSPredicate *) predicateVcardsForCategory: (NSString *) category
{
    if( category)
        return [NSPredicate predicateWithFormat:@"%@ in categories", category ];
    else
        return [NSPredicate predicateWithValue:YES];
}

- (NSPredicate *) predicateFilteredNumbers: (NSString *) searchString
{
    NSPredicate * numberPredicate =
    [NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings)
     {
         NSSet * evaluatedTels = [evaluatedObject valueForKey: @"tels"];
         for( id tel in evaluatedTels)
         {
             NSString * uri = [tel valueForKey: @"uri"];
             if(!uri)
             {
                 continue;
             }
             
             ParsedUri * parsed = [uri parseUri];
             if( [parsed.scheme isEqualToString:@"tel"] )
             {
                 NSUInteger index = 0;
                 if( [parsed.number length] >= 10)
                     index = [parsed.number length] - 10;
                 NSString * number = [parsed.number substringFromIndex: index];
                 if( [number rangeOfString:searchString].location != NSNotFound)
                     return YES;
             }
             NSString * digits = [parsed.username strippedDigits];
             if( [digits length] >= 10)
             {
                 NSUInteger index = digits.length - 10;
                 NSString * number = [digits substringFromIndex: index];
                 if( [number rangeOfString:searchString].location != NSNotFound)
                     return YES;
             }
             
             if ([parsed.username rangeOfString:searchString].location != NSNotFound) {
                 return YES;
             }
             if(parsed.hostname != nil && [parsed.hostname rangeOfString:searchString].location != NSNotFound)
                 return YES;
         }
         return NO;
     }];
    return numberPredicate;
}

- (NSPredicate *) predicateFilteredVcards:(NSString *)searchString
{
    NSPredicate * individualPredicate = [NSPredicate predicateWithFormat:@"(fullName CONTAINS[cd] %@ AND kind==\"individual\")",
                                         searchString];
    
    NSPredicate * groupPredicate = [NSPredicate predicateWithFormat:@"(fullName CONTAINS[cd] %@ AND self.tels.@count!=0 AND kind!=\"group\")", searchString];
    NSPredicate * numberPredicate = [self predicateFilteredNumbers: searchString];
    //  NSPredicate * individualPredicate = [NSPredicate predicateWithFormat:@"(fullName CONTAINS[cd] %@ AND %@ in kind)",searchString,@"individual"];
    
    return [NSCompoundPredicate orPredicateWithSubpredicates: @[ individualPredicate, groupPredicate, numberPredicate ]];
}
- (NSPredicate *) predicateFilteredVcards: (NSString *) searchString forCategory:(NSString *)category
{
    return [NSCompoundPredicate andPredicateWithSubpredicates: @[ [self predicateVcardsForCategory: category], [self predicateFilteredVcards: searchString]  ] ];
}
- (NSPredicate *) predicateFilteredFavoriteVcards: (NSString *) searchString
{
    return [NSCompoundPredicate andPredicateWithSubpredicates: @[ [self predicateFavoriteVcards], [self predicateFilteredVcards: searchString]  ] ];
}

// private
- (BOOL) hasSubstring: (NSString*) substring inString: (NSString*) string {
    if (substring == nil) {
        return NO;
    }
    
    if (string == nil) {
        return NO;
    }
    
    if ([string rangeOfString:substring].location == NSNotFound) {
        return NO;
    } else {
        return YES;
    }
}

@end
