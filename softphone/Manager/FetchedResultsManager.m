//
//  FetchedResultsManager.m
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "FetchedResultsManager.h"

@implementation FetchedResultsManager

+ (FetchedResultsManager*) sharedManager {
    static FetchedResultsManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[FetchedResultsManager alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedManager;
}

- (NSFetchedResultsController *) fetchedHistoryControllerWithTypeKeys: (NSSet *) historyTypeKeys
{
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    if( historyTypeKeys)
    {
        for( NSString * key in historyTypeKeys)
        {
            NSPredicate * predicate = [NSPredicate predicateWithFormat:@"type == %@ AND show == YES", key];
            if(!fetchRequest.predicate) fetchRequest.predicate = predicate;
            else
                fetchRequest.predicate = [NSCompoundPredicate orPredicateWithSubpredicates:@[fetchRequest.predicate, predicate]];
        }
    }
    fetchRequest.sortDescriptors = @[
                                     [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                     ];
    fetchRequest.fetchBatchSize = 50;
    fetchRequest.fetchLimit = 50;
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext:context sectionNameKeyPath: nil cacheName: nil];
}


- (NSFetchedResultsController *) fetchedHistoryControllerWithTypeKey: (NSString *) historyTypeKey
{
    DDLogDebug(@"Trying to fetch history from database");
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    if( historyTypeKey) {
        if ([historyTypeKey isEqualToString: kHistoryTypeMissed]) {
            fetchRequest.predicate = [NSPredicate predicateWithFormat:@"duration == 0 AND show == YES", historyTypeKey];
        }
        else {
            fetchRequest.predicate = [NSPredicate predicateWithFormat:@"type == %@ AND show == YES", historyTypeKey];
        }
    }
    else {
        fetchRequest.predicate = [NSPredicate predicateWithFormat:@"show == YES"];
    }
    
    fetchRequest.sortDescriptors = @[
                                     [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                     ];
    fetchRequest.fetchBatchSize = 40;
    fetchRequest.fetchLimit = 40;
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext:context sectionNameKeyPath: nil cacheName: nil];
}

- (NSFetchedResultsController *) fetchedHistoryControllerForIndividual: (NSManagedObjectID *) objectID {
    IndividualType * vcard = (IndividualType *)[[[DBManager sharedManager] moc] objectWithID: objectID];
    NSAssert([vcard isKindOfClass: [IndividualType class]], nil);
    
    //    if (![self hasCachedHistory]) {
    //        return nil;
    //    }
    NSMutableArray * array = [NSMutableArray new];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[ NSSortDescriptor alloc] initWithKey:@"time" ascending: NO] ];
    if( [vcard isKindOfClass: [IndividualType class]]){
        
        for( NumberType * number in vcard.tels) {
            
            
            [array addObject:number.uri];
        }
    }
    
    NSFetchedResultsController * controller = nil; // [NSFetchedResultsController new];
    if ([array count]) {
        
        fetchRequest.predicate = [NSPredicate predicateWithFormat:@"(uri in %@)", [NSArray arrayWithArray:array]];
        fetchRequest.fetchLimit = 3;
        controller = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath: nil cacheName: nil];
        
        return controller;
    }else{
        return controller;
        
    }
}

#pragma mark - Conversations
/* nil returns all conversations */
- (NSFetchedResultsController *) fetchedConversationsWithSearchString: (NSString *) searchString
{
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kConversationTypeEntityName inManagedObjectContext:context];
    fetchRequest.sortDescriptors = @[
                                     [[NSSortDescriptor alloc] initWithKey:@"lastModified" ascending:NO]
                                     ];
    if( searchString && [searchString length] )
    {
        NSSet * set = [[DBManager sharedManager] imppForSearchString: searchString];
        fetchRequest.predicate = [NSPredicate predicateWithFormat: @"impp IN %@", set ];
    }
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext:context sectionNameKeyPath: nil cacheName:nil];
}



/* fetch all vcards with possible match */
- (NSFetchedResultsController *) fetchedMessagesForConversationWithImpp: (NSString *) impp
{
    ConversationType * conversation = [[DBManager sharedManager] conversationFindOrCreate: impp];
    
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kMessageTypeEntityName inManagedObjectContext:context];
    fetchRequest.sortDescriptors = @[
                                     [[NSSortDescriptor alloc] initWithKey:@"date" ascending: YES]
                                     ];
    //fetchRequest.predicate = [ NSPredicate predicateWithFormat:@"conversation.objectID==%@", conversation.objectID];
    fetchRequest.predicate = [ NSPredicate predicateWithFormat:@"conversation==%@", conversation];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext:context sectionNameKeyPath: nil cacheName:nil];
}

/* fetch all groups containing at least one individual */
- (NSFetchedResultsController *) fetchedGroupsController {
    return [self fetchedGroupsControllerForCategory: nil];
}

- (NSFetchedResultsController *) fetchedGroupsControllerForCategory: (NSString *) category {
    return [[NSFetchedResultsController alloc] initWithFetchRequest: [self fetchRequestGroupsForCategoryType: category]
                                               managedObjectContext: [[DBManager sharedManager] moc]
                                                 sectionNameKeyPath: nil
                                                          cacheName: nil];
}

/* fetch all vcards with possible match */
- (NSFetchedResultsController *) fetchedVcardsForCategory: (NSString *) category; {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateVcardsForCategory: category];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

- (NSFetchedResultsController *) fetchedFavoriteVcards {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateFavoriteVcards];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

// private
- (NSFetchRequest *) fetchRequestGroupsForCategoryType: (NSString *) categoryType
{
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kGroupTypeEntityName inManagedObjectContext:[[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[[[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES]];
    NSPredicate * predicate = [NSPredicate predicateWithFormat:@"participants.@count!=0"];
    if( categoryType )
    {
        predicate = [NSCompoundPredicate andPredicateWithSubpredicates: @[predicate, [NSPredicate predicateWithFormat:@"%@ in categories", categoryType]]];
    }
    fetchRequest.predicate = predicate;
    
    return fetchRequest;
}

- (NSFetchedResultsController *) fetchedVcardsWithNumberSearchString: (NSString *) searchString {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredNumbers: searchString];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

- (NSFetchedResultsController *) fetchedVcardsWithSearchString: (NSString *) searchString {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    //fetchRequest.predicate = [self predicateFilteredVcards: searchString];
    fetchRequest.predicate = [NSCompoundPredicate andPredicateWithSubpredicates:@[
                                                                                  [[DBHelper sharedHelper] predicateFilteredVcards: searchString],
                                                                                  [NSPredicate predicateWithFormat:@"NOT( (%@ in categories) OR (%@ in categories))",
                                                                                   kMobileContactType, kTemporaryContactType ]
                                                                                  ]
                              ];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

- (NSFetchedResultsController *) fetchedFavoriteVcardsWithSearchString: (NSString *) searchString {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredFavoriteVcards: searchString];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

- (NSFetchedResultsController *) fetchedVcardsWithSearchString: (NSString *) searchString forCategory: (NSString *) category {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardComplexTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.sortDescriptors = @[ [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES ] ];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredVcards: searchString forCategory: category];
    // NSPredicate * individualPredicate = [NSPredicate predicateWithFormat:@"(%@ in kind)",@"individual"];
    // fetchRequest.predicate = individualPredicate;
    NSFetchedResultsController *fetchedResultsController = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
    
    NSError * error;
    NSArray * fetchedObjects = [[[DBManager sharedManager] moc] executeFetchRequest: fetchRequest error: &error];
    if( error){
        DDLogError(@"fetchedArray: fetch error: %@", error.debugDescription);
    }
    DDLogDebug(@"fetchedArray -> %@", fetchedObjects.debugDescription);
    
    return fetchedResultsController;
}

- (NSFetchedResultsController *) fetchedNumbers: (NSString *) searchString {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kNumberTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredNumbers: searchString];
    return [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest managedObjectContext: [[DBManager sharedManager] moc] sectionNameKeyPath:nil cacheName:nil];
}

/*** Main ***************************************************************************************************/
- (NSFetchedResultsController *)mobileFetchedResultsController {
    
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    // Create and configure a fetch request with the Book entity.
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:kVcardEntityName
                                              inManagedObjectContext:context];
    [fetchRequest setEntity:entity];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"(%@ in categories)", kMobileContactType];
    
    // Create the sort descriptors array.
    NSSortDescriptor *groupDescriptor = [[NSSortDescriptor alloc] initWithKey:@"overhead" ascending:YES];
    NSSortDescriptor *titleDescriptor = [[NSSortDescriptor alloc] initWithKey:@"fullName" ascending:YES];
    NSArray *sortDescriptors = @[groupDescriptor, titleDescriptor];
    [fetchRequest setSortDescriptors:sortDescriptors];
    
    // Create and initialize the fetch results controller.
    NSFetchedResultsController *fetchedResultsController = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest
                                                                                               managedObjectContext:context
                                                                                                 sectionNameKeyPath:@"overhead"
                                                                                                          cacheName:nil];
    return fetchedResultsController;
}

// assounts SIP
- (NSFetchedResultsController *) fetchedAccounts {
    
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:@"AccountSIP" inManagedObjectContext:[[DBManager sharedManager] moc]];
    [fetchRequest setEntity:entity];
    
    
    NSSortDescriptor *sortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"creationDate" ascending:YES];
    [fetchRequest setSortDescriptors:[NSArray arrayWithObjects:sortDescriptor, nil]];
    
    NSFetchedResultsController * fetchedAccounts = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest
                                                                                       managedObjectContext:[[DBManager sharedManager] moc]
                                                                                         sectionNameKeyPath:nil
                                                                                                  cacheName:nil];
    
    return fetchedAccounts;
}

@end
