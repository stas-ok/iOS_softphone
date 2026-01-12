//
//  FetchedResultsManager.h
//  softphone
//
//  Created by Anton Shavarin on 23/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import "DBManager.h"
#import "ConversationType.h"
#import "MessageType.h"
#import "DBHelper.h"

@interface FetchedResultsManager : NSObject

+ (FetchedResultsManager*) sharedManager;

- (NSFetchedResultsController *) fetchedHistoryControllerWithTypeKeys: (NSSet *) historyTypeKeys;
- (NSFetchedResultsController *) fetchedHistoryControllerWithTypeKey: (NSString *) historyTypeKey;
- (NSFetchedResultsController *) fetchedHistoryControllerForIndividual: (NSManagedObjectID *) objectID;
/* nil returns all conversations */
- (NSFetchedResultsController *) fetchedConversationsWithSearchString: (NSString *) searchString;
/* fetch all messages for conversation */
- (NSFetchedResultsController *) fetchedMessagesForConversationWithImpp: (NSString *) imppUri;
/* fetch all groups containing at least one individual */
- (NSFetchedResultsController *) fetchedGroupsController;
- (NSFetchedResultsController *) fetchedGroupsControllerForCategory: (NSString *) category;
/* fetch all vcards with possible match */
- (NSFetchedResultsController *) fetchedVcardsForCategory: (NSString *) category;
- (NSFetchedResultsController *) fetchedFavoriteVcards;
/* for comaptibility fetch non-mobile contacts */
- (NSFetchedResultsController *) fetchedVcardsWithSearchString: (NSString *) searchString;
- (NSFetchedResultsController *) fetchedFavoriteVcardsWithSearchString: (NSString *) searchString;
- (NSFetchedResultsController *) fetchedVcardsWithSearchString: (NSString *) searchString forCategory: (NSString *) category;
- (NSFetchedResultsController *) fetchedVcardsWithNumberSearchString: (NSString *) searchString;
// accounts SIP
- (NSFetchedResultsController *) fetchedAccounts;

@end
