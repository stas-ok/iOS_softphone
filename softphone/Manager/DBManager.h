//
//  DBManager.h
//  softphone
//
//  Created by Anton Shavarin on 16/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreData/CoreData.h>
#import "VcardModel.h"
#import "NumberTypeModel.h"
#import "DBAdapter.h"
#import "ConversationType.h"
#import "MessageType.h"

#import <AddressBook/AddressBook.h>

#import "Vcard.h"
#import "NumberType.h"
#import "CallHistoryType.h"
#import "LocalContactsManager.h"
#import "AccountSIP.h"
#import "WebServiceManager.h"
#import "GroupType.h"
#import "IndividualType.h"
#import "Constants.h"
#import "DBHelper.h"


@interface DBManager : NSObject

+ (DBManager*) sharedManager;

@property (readonly, strong, nonatomic) NSManagedObjectContext * moc;
@property (readonly, strong, nonatomic) NSManagedObjectModel * managedObjectModel;
@property (readonly, strong, nonatomic) NSPersistentStoreCoordinator * persistentStoreCoordinator;

- (id) init;

- (void) insertContactsIntoDB: (NSMutableArray<VcardModel*>*) vcards;
- (void) getLocalContactsFromPhone;
- (void) disposeContacts;

// Call History
- (void) addCallHistoryDictionary: (NSDictionary *) dictionary;
- (void) addMissedCallHistory: (ReceivedCall *) receivedCall;
- (void) removeCallHistoryEntry: (NSManagedObjectID *) objectID;
- (void) resetCallHistory;
- (BOOL) hasCachedHistory;
- (NSArray*) getAllHistoryRecords;
- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomain;
- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithShow: (BOOL) show;
- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKey: (NSString*) historyTypeKey;
- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKeys: (NSSet*) historyTypeKeys;

// Conversations
- (void) resetConversations;
- (void) removeConversation: (NSManagedObjectID *) objectID;
- (BOOL) conversationIsExisting: (NSString *) impp;
- (ConversationType *) conversationFindOrCreate: (NSString *) impp;
// Conversation: Messages
- (void) addIncomingMessage: (NSString *) text remoteContact: (NSString *) impp;
- (void) addFailedMessage:  (NSString *) text remoteContact: (NSString *) impp;
- (void) addOutgoingMessage: (NSString *) text remoteContact: (NSString *) impp msgID: (uint32_t) msgID;
// Util
- (NSSet *) imppForSearchString: (NSString * ) searchString;
// Contacts
- (Vcard *) findNumberByUri:(NSString *)uri;
- (NumberType *) findNumberUri:(NSString *)uri;
- (void) resetContacts;
// Account
- (BOOL) addAccount:(NSDictionary *)accoundDic;

#pragma mark Account SIP
- (AccountSIP *) accountSIP;
- (NSArray *) accounts;

#pragma mark - Contacts
- (void) parseContactWithContact:(CNContact *)contact inObjectID:(NSManagedObjectID *)objectID;
- (BOOL) parseContactWithContact:(CNContact *)contact;

// From contacts details
- (NSManagedObjectID *) setPresence: (BOOL) wantsPresence vcard: (NSManagedObjectID *) objectID;
- (NSManagedObjectID *) setFavorite: (BOOL) isFavorite vcard: (NSManagedObjectID *) objectID;

- (NSManagedObject *)objectWithID:(NSManagedObjectID *)objectID;
- (NumberType *) numberForUri: (NSString *) searchURI;
- (Vcard *) vcardForUri: (NSString *) uri;
- (IndividualType *) individualForImpp: (NSString *) impp;
- (NSSet *) imppURIs;

@end
