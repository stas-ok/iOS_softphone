//
//  DBManager.m
//  softphone
//
//  Created by Anton Shavarin on 16/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "DBManager.h"
//
@interface DBManager ()

@property (readwrite, strong, nonatomic) NSManagedObjectContext * moc;
@property (readwrite, strong, nonatomic) NSManagedObjectModel * managedObjectModel;
@property (readwrite, strong, nonatomic) NSPersistentStoreCoordinator * persistentStoreCoordinator;

@end

@implementation DBManager

// @synthesize persistentStoreCoordinator, moc, managedObjectModel;

AccountSIP *saveAcountSIP;

#pragma mark - Initialization
+ (DBManager*) sharedManager {
    static DBManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [[DBManager alloc] init];
        // Do any other initialisation stuff here
    });
    return sharedManager;
}

- (id) init {
    self = [super init];
    if (self) {
        // Create a new managed object context
        // Set its persistent store coordinator
//        moc = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
//        persistentStoreCoordinator = [self persistentStoreCoordinator];
//        [moc setPersistentStoreCoordinator:persistentStoreCoordinator];
        
        // Register for context save changes notification
//        [[NSNotificationCenter defaultCenter] addObserver:self
//                                                 selector:@selector(changes:)
//                                                     name:NSManagedObjectContextDidSaveNotification
//                                                   object:moc];
        
        // for errors
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(insertEndedWithError:)
                                                     name:kContactsQueryDidCompleteNotificationWithError
                                                   object:nil];
    }
    
    return self;
}

- (NSManagedObjectContext *) moc{
    /** Returns the managed object context for the application (which is already bound to the persistent store coordinator for the application.) **/
    if (_moc != nil) {
        return _moc;
    }
    
    NSPersistentStoreCoordinator *coordinator = [self persistentStoreCoordinator];
    if (!coordinator) {
        DDLogDebug(@"\n\n\r Not coordinator ???\n\n\r");
        return nil;
    }
    
    // Create the main thread.
    _moc = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSMainQueueConcurrencyType];
    [_moc setPersistentStoreCoordinator:coordinator];
    return _moc;
    
}


- (NSPersistentStoreCoordinator *)persistentStoreCoordinator {
    // The persistent store coordinator for the application. This implementation creates and return a coordinator, having added the store for the application to it.
    if (_persistentStoreCoordinator != nil) {
        return _persistentStoreCoordinator;
    }
    
    NSError *error = nil;
    // Set up the persistent store coordinator.
    NSURL *storeURL = [self storeURL];
    DDLogDebug(@"Database url: %@", storeURL);
    _persistentStoreCoordinator = [[NSPersistentStoreCoordinator alloc] initWithManagedObjectModel:self.managedObjectModel];
    NSDictionary *options = @{NSMigratePersistentStoresAutomaticallyOption:@YES,
                              NSInferMappingModelAutomaticallyOption:@YES};
    
    if (![_persistentStoreCoordinator addPersistentStoreWithType: NSBinaryStoreType // NSSQLiteStoreType //
                                                   configuration: nil
                                                             URL: storeURL
                                                         options: options
                                                           error: &error]) {
        DDLogDebug(@"Error: %@", [error localizedDescription]);
    }
    
    NSAssert(error == nil, @"Can't initialize stack!");
    return _persistentStoreCoordinator;
}

- (NSManagedObjectModel *)managedObjectModel {
    
    // The managed object model for the application. It is a fatal error for the application not to be able to find and load its model.
    if (_managedObjectModel != nil) {
        return _managedObjectModel;
    }
    
    // Set up the managed object model.
    NSURL *modelURL = [[NSBundle mainBundle] URLForResource: @"vcard" withExtension: @"momd"];
    if (modelURL) {
        _managedObjectModel = [[NSManagedObjectModel alloc] initWithContentsOfURL: modelURL];
        return _managedObjectModel;
    }else{
        return nil;
    }
}

- (NSManagedObject *) objectWithID: (NSManagedObjectID *) objectID {
    NSError * err;
    if( !objectID) return nil;
    if( [_moc respondsToSelector: @selector(existingObjectWithID:error:)]){
        return [_moc existingObjectWithID: objectID error: &err];
    }
    else
        return [_moc objectWithID: objectID];
}

#pragma mark - End of initialization

- (void) changes:(NSNotification*)notification {
    
//    NSLog(@"\n\n notification %@ \n\n", notification);
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.moc mergeChangesFromContextDidSaveNotification:notification];
        [[NSNotificationCenter defaultCenter] postNotificationName:kContactsDidChangeNotification object:nil];
     //   self->_dateModification = nil;
        
    });

//    [[NSNotificationCenter defaultCenter] removeObserver:self
//                                                    name:NSManagedObjectContextDidSaveNotification
//                                                  object:_moc];
}

- (void) insertEndedWithError:(NSNotification *)notif {
    // Check this!
    /// !!!
    DDLogDebug(@"Unable to load remote contacts, trying to load local contacts now.");
    [[NSNotificationCenter defaultCenter] postNotificationName:kLocalContactsStart object:nil];
}

- (void) insertContactsIntoDB: (NSMutableArray<VcardModel*>*) vcards {
    
    // Change this later
    NSArray * existingVcards = [self vcardsFromContext: self.moc];
    NSArray * existingNumbers = [self numbersFromContext: self.moc];
    
    // result card
    Vcard * vcard = nil;
    NSUInteger vcardIndex = 0;
    NSUInteger numberIndex = 0;
    
    // Check if current card is not a duplicated
    for (VcardModel* card in vcards) {
        /* find existing record*/
        vcard = [[DBAdapter sharedAdapter] findExistingRecordInList:existingVcards andModel:card];
        
        if( vcard == nil) {
            if( [card.kind isEqualToString: kVcardKindGroup ]){
                vcard = [NSEntityDescription insertNewObjectForEntityForName: kGroupTypeEntityName inManagedObjectContext: _moc];
            }
            else if( [card.kind isEqualToString: kVcardKindIndividual ])
            {
                vcard = [NSEntityDescription insertNewObjectForEntityForName: kIndividualTypeEntityName inManagedObjectContext: _moc];
            }
        }
        
        if( vcard ){
            [[DBAdapter sharedAdapter] fillVCardWithData:vcard fromModel:card andIndex:vcardIndex];
        }
        else {
            continue;
        }
        
        // done with vcard itself, searching through tels now
        if (card.telNumbers != nil) {
            if (card.telNumbers.count > 0) {
                for (NumberTypeModel* telnumber in card.telNumbers) {
                    // check this condition
                    if (telnumber.uri != nil && ![telnumber.uri  isEqualToString: @""]) {
                        {
                            if( [telnumber.uri hasPrefix: @"tel:"])
                            {
                                NSString * strippedDigits = [telnumber.uri strippedDigits];
                                if( ![strippedDigits length])
                                {
                                    NSLog(@"Invalid uri: %@ for contact: %@", telnumber.uri, vcard.fullName);
                                    DDLogDebug(@"Invalid uri: %@ for contact: %@", telnumber.uri, vcard.fullName);
                                    continue;
                                }
                                telnumber.uri = [NSString stringWithFormat:@"tel:%@", [telnumber.uri strippedDigits] ];
                            }
                            
                            if( [telnumber.uri hasPrefix: @"tel:"] || [telnumber.uri hasPrefix:@"sip:"] )
                            {
                                NumberType * number = nil;
                                for( NumberType * n in existingNumbers)
                                {
                                    if( [n.uri isEqualToString: telnumber.uri] )
                                    {
                                        number = n;
                                        break;
                                    }
                                }
                                if( !number){
                                    number = (NumberType *)[NSEntityDescription insertNewObjectForEntityForName: kNumberTypeEntityName inManagedObjectContext: _moc];
                                }
                                
                                if( number )
                                {
                                    [[DBAdapter sharedAdapter] fillTelNumberWithData:number fromNumberModel:telnumber withIndex:numberIndex andVCard:vcard];
                                }
                            }
                            else
                            {
                                // DDLogDebug(@"Invalid scheme for URI: %@", uri);
                                
                            }
                            // tels collection loop end here
                        }
                    }
                }

                // vcard telephone collection loop end here
            }
            else {
                DDLogDebug(@"vcard tel collection is empty");
                continue;
            }
        }
        else {
            DDLogDebug(@"vcard tel collection is not initialized");
            continue;
        }
        
        // dispose internal objects
        vcard = nil;
    }
    // vcard loop ends here
    // Group logic goes here
    existingVcards = [self vcardsFromContext: _moc];
    existingNumbers = [self numbersFromContext: _moc];
    
    //     Search though existing cards, find proper uids and insert those to group vcards
    NSMutableArray<Vcard*>* groupVCards = [[NSMutableArray alloc] init];
    for (Vcard* card in vcards) {
        if ([card.kind isEqualToString:kVcardKindGroup]) {
            [groupVCards addObject:card];
        }
    }
    
    for (Vcard* card in groupVCards) {
        for (VcardModel* parentCardModel in vcards) {
            if ([card.fullName isEqualToString:parentCardModel.fullName]) {
                // this is the needed card
                GroupType * group = nil;
                // group is nil here! fix this
                for( Vcard * v in existingVcards )
                {
                    if( [v.kind isEqualToString: kVcardKindGroup ] &&
                       [v.fullName isEqualToString: parentCardModel.fullName] )
                    {
                        group = (GroupType *)v;
                        break;
                    }
                }
                
                NSMutableOrderedSet* participants = [[NSMutableOrderedSet alloc] init];
                
                for (VcardModel* cardModel in vcards) {
                    if ([parentCardModel.participants containsObject:cardModel.uid]) {
                        [participants addObject: cardModel.uid];
                    }
                }
                NSArray * members = [existingVcards filteredArrayUsingPredicate: [NSPredicate predicateWithFormat:@"uid IN %@", participants]];
                NSArray * sorted = [members sortedArrayUsingDescriptors:@[[NSSortDescriptor sortDescriptorWithKey:@"fullName"
                                                                                                        ascending:YES
                                                                                                         selector:@selector(localizedStandardCompare:)]]];
                /* add sorted members */
                for( IndividualType * individual in sorted){
                    [group addParticipantsObject: individual ];
                }
            }
        }
    }
    
    
   // if ([self saveContext:self.moc]){
        DDLogDebug(@"context->server contact->save");
        [[NSNotificationCenter defaultCenter] postNotificationName:kContactsDidChangeNotification object:nil];
        
//    }else{
//        DDLogDebug(@"context->server contact->not seve");
//    }
    
    
}

- (void) getLocalContactsFromPhone {
    if ([CNContactStore class]) {
        //ios9 or later
        CNEntityType entityType = CNEntityTypeContacts;
        CNContactStore * contactStore = [[CNContactStore alloc] init];
        [contactStore requestAccessForEntityType:entityType
                               completionHandler:^(BOOL granted, NSError * _Nullable error) {
                                   NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
                                   [def setBool:granted forKey:@"ContactGranted"];
                                   if([def synchronize]){
                                       if (granted) {
                                           [self addMobileContact:granted];
                                       }else{
                                           dispatch_async(dispatch_get_main_queue(), ^{
                                               [NSNotificationCenter.defaultCenter postNotificationName:kUpdateContact object:nil];
                                           });
                                       }
                                       [[NSNotificationCenter defaultCenter] postNotificationName:kSubscriptionsStart object:nil];
                                   }
                                   else {
                                       [[NSNotificationCenter defaultCenter] postNotificationName:kSubscriptionsStart object:nil];
                                   }
                               }];
        
    }
}

- (void) addMobileContact:(BOOL)isGranted{
    dispatch_queue_t request_queue = dispatch_queue_create("ru.rt.softphone.queryCNContacts", NULL);
    dispatch_async(request_queue, ^{
        [[LocalContactsManager shared] requestContact:isGranted];
    });
}

#pragma mark - Disposal
- (void) disposeContacts {
    
    NSError *error = nil;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kVcardEntityName inManagedObjectContext:_moc];
    NSPredicate * predicate = [NSPredicate predicateWithFormat:@"isLocal==NO OR presence==YES"];
    fetchRequest.predicate = predicate;
    fetchRequest.entity = entityDescription;
    NSArray *array = [_moc executeFetchRequest:fetchRequest error:&error];
    
    for (Vcard * object in array) {
        if ([object.presence boolValue]){
            DDLogDebug(@"Vcard - %@ -> %@",object.fullName,[object.presence boolValue] ?@"Yes":@"NO");
            object.presence = @(NO);
            [[NSNotificationCenter defaultCenter] postNotificationName: kContactPresenceDidChangeNotification object: object.objectID];
        }
    }
    
    for (Vcard * object in array) {
        [self.moc deleteObject:object];
    }
    
    if ([self saveContext:_moc]) {
        NSLog(@"Contacts done");
    }
}

- (BOOL) isDatabaseRemovalNeeded {
    // print version db
    BOOL __block needRemove = NO;
    
    NSSet *modelIndentity = self.managedObjectModel.versionIdentifiers;
    NSString *version = [modelIndentity anyObject];
    NSString *versionModel = [NSString stringWithFormat:@"model : %@", version];
    printf("\n %s \n\r",[versionModel UTF8String]);

    NSString *oldModel = [NSUserDefaults.standardUserDefaults objectForKey:@"model_db"];
    if (oldModel.length){
        if ([version isEqualToString:oldModel]) {
            DDLogDebug(@"Nothing has changed");
            needRemove = NO;
        }else{
            DDLogDebug(@"Something has changed");
            needRemove = YES;
            [NSUserDefaults.standardUserDefaults setObject:version forKey:@"model_db"];
            [NSUserDefaults.standardUserDefaults synchronize];

            dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                         (int64_t)(1 * NSEC_PER_SEC)),
                           dispatch_get_main_queue(), ^{
                               saveAcountSIP = [self accountSIP];

                               if ([self deleteStore]) {
                                   self->_moc = nil;
                                   self->_managedObjectModel = nil;
                                   self->_persistentStoreCoordinator = nil;
                                   DDLogDebug(@"Database deleted");
                                   sleep(3);
                               }else{
                                   DDLogDebug(@"Database not deleted");
                               }
                               if (saveAcountSIP) {
                                   NSMutableDictionary *accountDic = [[DBAdapter sharedAdapter] createAccountDictionaryFromAccountSip:saveAcountSIP];
                                   DDLogDebug(@"saveAcountSIP %@", accountDic);
//                                   [self accountAdd:accountDic];
                                   saveAcountSIP = nil;
                                   needRemove = NO;
//                                   [Show.share showRootController]; // !!! attempt to access UI from manager
                               }else{
                                   //                                   [Show.share showAccountVC:YES];
                               }
                               [self getLocalContactsFromPhone];

                           });

        }
    }
    
    return needRemove;
}

- (BOOL)deleteStore {
    NSString *path = [[self storeURL] path];
    DDLogDebug(@"path DB -> %@", path);
    NSError *error = nil;
    BOOL didDelete = [[NSFileManager defaultManager] removeItemAtPath:path error:&error];
    if (error) {
        DDLogDebug(@"Error -> %@", error.localizedDescription);
    }
    //    NSAssert(error == nil, @"Fail to delete database");
    return didDelete;
}

#pragma mark - Private methods
// private method
- (NSArray *) vcardsFromContext:(NSManagedObjectContext *) context {
    NSError * error;
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kVcardEntityName inManagedObjectContext:context];
    NSArray * fetchedObjects = [context executeFetchRequest: fetchRequest error: &error];
    if( error){
        DDLogDebug(@"vcardsFromContext: fetch error: %@", error.debugDescription);
    }
    return fetchedObjects;
}

// private method
- (NSArray *) numbersFromContext: (NSManagedObjectContext *) context
{
    NSError * error;
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kNumberTypeEntityName inManagedObjectContext:context];
    NSArray * fetchedObjects = [context executeFetchRequest: fetchRequest error: &error];
    if( error) {
        DDLogDebug(@"numbersFromContext: fetch error: %@", error.debugDescription);
    }
    return fetchedObjects;
}

- (AccountSIP *) accountSIP {
    NSError *error = nil;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:@"AccountSIP" inManagedObjectContext:_moc];
    [fetchRequest setEntity:entity];
    fetchRequest.sortDescriptors = @[[NSSortDescriptor sortDescriptorWithKey:@"creationDate" ascending:YES]];
    NSArray * array = [_moc executeFetchRequest:fetchRequest error:&error];
    if(error)
        DDLogDebug(@"%@", [error localizedDescription]);
    AccountSIP * accountSIP = nil;
    if (self.accounts.count)
        accountSIP = [array firstObject];
    return accountSIP;
}

- (NSArray *) accounts {
    NSError *error = nil;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:@"AccountSIP" inManagedObjectContext:_moc];
    [fetchRequest setEntity:entity];
    NSArray * array = [_moc executeFetchRequest:fetchRequest error:&error];
    if(error)
        DDLogDebug(@"%@", [error localizedDescription]);
    
    return array;
}

#pragma mark - Paths
- (NSURL *)storeURL {
    // NSString *storeFilename = @"vcard.sqlite";
    NSString *storeFilename = @"vcards.bin";
    return [[self applicationDocumentsDirectory] URLByAppendingPathComponent:storeFilename];
}

- (NSURL *)applicationDocumentsDirectory {
    // The directory the application uses to store the Core Data store file. This code uses a directory named "com.integrit.crystalvuer" in the application's documents directory.
    return [[[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask] lastObject];
}

#pragma mark - Call History
- (void) addMissedCallHistory: (ReceivedCall *) receivedCall {
    DDLogDebug(@"\n DBManager adding new call history \n");
    
    // try to find existing call
    // Crutches & bicycles. Ok, here we go.
    NumberType* telNumber = [[DBManager sharedManager] findNumberUri:[NSString stringWithFormat:@"sip:%@", receivedCall.callerName]];
    
    if (telNumber==nil) {
        // Yay, more crutches
        telNumber = [[DBManager sharedManager] findNumberUri:[NSString stringWithFormat:@"tel:%@", receivedCall.callerName]];
    }
    
    NSManagedObjectContext * context = _moc;
    
    CallHistoryType * history = [NSEntityDescription insertNewObjectForEntityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    history.type = kHistoryTypeIn; // incoming
    history.time = receivedCall.callDate;
    history.duration = [NSNumber numberWithInt:0];
    
    if (telNumber == nil) {
        history.uri = receivedCall.callerName;
    }
    else {
        history.uri = telNumber.uri;
    }
    
    [self addCallHistoryToDB:history andManagedContext:context];
}

- (void) addCallHistoryDictionary: (NSDictionary *) dictionary
{
    DDLogDebug(@"\n DBManager adding new call history \n");
    NSManagedObjectContext * context = _moc;
    Parsed *parsedCall = [[Parsed alloc] init];
    if ([parsedCall parsedCallHistory:dictionary]) {
        CallHistoryType * history = [NSEntityDescription insertNewObjectForEntityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
        history.type = parsedCall.type;
        history.time = parsedCall.date;
        history.duration = parsedCall.duration;
        history.uri = parsedCall.uri;
        
        [self addCallHistoryToDB:history andManagedContext:context];
    }
}

// private
- (void) addCallHistoryToDB: (CallHistoryType*) history andManagedContext: (NSManagedObjectContext*) context {
    if ([[Tools.shared latticeUri] length]) {
        history.latticeUri = [Tools.shared latticeUri];
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSNotificationCenter.defaultCenter postNotificationName:kContactsDidChangeNotification object:nil];
    });
    NSError * error = nil;
    [context save:&error];
    if (error) {
        DDLogError(@"Call history save:&error | %@", error.userInfo);
    }else {
        DDLogDebug(@"\n Call history successfully added \n");
    }
    
    /* limit max size */
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    fetchRequest.sortDescriptors = @[ [[ NSSortDescriptor alloc] initWithKey:@"time" ascending:YES] ];
    
    NSUInteger historyEntries = [context countForFetchRequest:fetchRequest error:&error];
    if( error != nil ) {
        NSArray * detailedErrors = [[error userInfo] objectForKey:NSDetailedErrorsKey];
        for( NSError * e in detailedErrors)
        {
            DDLogDebug(@"Detailed error: %@", [e userInfo]);
        }
    }
    if( historyEntries > 50 ){
        NSArray * entries = [context executeFetchRequest:fetchRequest error:&error];
        if( error == nil)
        {
            CallHistoryType * call = [entries firstObject];
            DDLogDebug(@"Deleting object with time: %@", call.time );
            [context deleteObject: [entries firstObject]];
        }
    }
    [context save:&error];
    if (error) {
        DDLogError(@"save:&error | %@", error.userInfo);
    }
}

- (NSArray*) getAllHistoryRecords {
    
    NSFetchRequest *request = [[NSFetchRequest alloc]initWithEntityName:@"CallHistoryType"];
    
    NSError *error = nil;
    
    NSArray *results = [_moc executeFetchRequest:request error:&error];
    
    if (error != nil) {
        DDLogError(@"Exception has been thrown in getAllHistoryRecords");
    }
    
    return results;
}

- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomain {
    NSFetchRequest *request = [[NSFetchRequest alloc]initWithEntityName:@"CallHistoryType"];
    
    NSError *error = nil;
    
    request.sortDescriptors = @[
                                [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                ];
    
    NSArray *results = [_moc executeFetchRequest:request error:&error];
    
    if (error != nil) {
        DDLogError(@"Exception has been thrown in getAllHistoryRecords");
    }
    
    NSMutableArray* domainResults = [[NSMutableArray alloc] init];
    NSString* currentDomain = [[SettingsManager sharedSettingsManager] AccountSipDomain];
    for (CallHistoryType* history in results) {
        // check if domain is equal to current one
        if ([[history uri] hasSuffix:currentDomain]) {
            [domainResults addObject:history];
        }
    }
    
    return domainResults;
}

- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKey: (NSString*) historyTypeKey {
    NSFetchRequest *request = [[NSFetchRequest alloc]initWithEntityName:@"CallHistoryType"];
    
    NSError *error = nil;
    
    if( historyTypeKey) {
        if ([historyTypeKey isEqualToString: kHistoryTypeMissed]) {
            request.predicate = [NSPredicate predicateWithFormat:@"duration == 0 AND show == YES", historyTypeKey];
        }
        else {
            request.predicate = [NSPredicate predicateWithFormat:@"type == %@ AND show == YES", historyTypeKey];
        }
    }
    else {
        request.predicate = [NSPredicate predicateWithFormat:@"show == YES"];
    }
    
    request.sortDescriptors = @[
                                [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                ];
    
    NSArray *results = [_moc executeFetchRequest:request error:&error];
    
    if (error != nil) {
        DDLogError(@"Exception has been thrown in getAllHistoryRecords");
    }
    
    NSMutableArray* domainResults = [[NSMutableArray alloc] init];
    NSString* currentDomain = [[SettingsManager sharedSettingsManager] AccountSipDomain];
    for (CallHistoryType* history in results) {
        // check if domain is equal to current one
        if ([[history uri] hasSuffix:currentDomain]) {
            [domainResults addObject:history];
        }
    }
    
    return domainResults;
}

- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithShow: (BOOL) show {
    NSFetchRequest *request = [[NSFetchRequest alloc]initWithEntityName:@"CallHistoryType"];
    
    NSError *error = nil;
    
    if (show) {
        request.predicate = [NSPredicate predicateWithFormat:@"show == %@", show];
    }
    
    request.sortDescriptors = @[
                                [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                ];
    
    NSArray *results = [self.moc executeFetchRequest:request error:&error];
    
    if (error != nil) {
        DDLogError(@"Exception has been thrown in getAllHistoryRecords");
    }
    
    NSMutableArray* domainResults = [[NSMutableArray alloc] init];
    NSString* currentDomain = [[SettingsManager sharedSettingsManager] AccountSipDomain];
    for (CallHistoryType* history in results) {
        // check if domain is equal to current one
        if ([[history uri] hasSuffix:currentDomain]) {
            [domainResults addObject:history];
        }
    }
    
    return domainResults;
}

- (NSMutableArray*) getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKeys: (NSSet*) historyTypeKeys {
    NSFetchRequest *request = [[NSFetchRequest alloc]initWithEntityName:@"CallHistoryType"];
    
    NSError *error = nil;
    
    if( historyTypeKeys)
    {
        for( NSString * key in historyTypeKeys)
        {
            NSPredicate * predicate = [NSPredicate predicateWithFormat:@"type == %@ AND show == YES", key];
            if(!request.predicate) request.predicate = predicate;
            else
            request.predicate = [NSCompoundPredicate orPredicateWithSubpredicates:@[request.predicate, predicate]];
        }
    }
    request.sortDescriptors = @[
                                     [[NSSortDescriptor alloc] initWithKey:@"time" ascending:NO]
                                     ];
    request.fetchBatchSize = 50;
    request.fetchLimit = 50;
    
    NSArray *results = [_moc executeFetchRequest:request error:&error];
    
    if (error != nil) {
        DDLogError(@"Exception has been thrown in getAllHistoryRecords");
    }
    
    NSMutableArray* domainResults = [[NSMutableArray alloc] init];
    NSString* currentDomain = [[SettingsManager sharedSettingsManager] AccountSipDomain];
    for (CallHistoryType* history in results) {
        // check if domain is equal to current one
        if ([[history uri] hasSuffix:currentDomain]) {
            [domainResults addObject:history];
        }
    }
    
    return domainResults;
}

- (void) resetCallHistory {
    /* reset call history  only */
    NSManagedObjectContext * context = _moc;
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    fetchRequest.sortDescriptors = @[ [[ NSSortDescriptor alloc] initWithKey:@"time" ascending:YES] ];
    NSError * error = nil;
    NSArray * history = [context executeFetchRequest:fetchRequest error:&error ];
    if( error == nil) {
        for( CallHistoryType * call in history){
            call.show = @(NO);
            [context deleteObject: call];
        }
        
        /* save context */
        [self saveContext:context];
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [[NSNotificationCenter defaultCenter] postNotificationName:kContactsDidChangeNotification object:nil];
        });
    }
}

- (void) removeCallHistoryEntry: (NSManagedObjectID *) objectID {
    CallHistoryType * history;
    //NSError * error = nil;
    NSManagedObjectContext * context = self.moc;
    history = (CallHistoryType *)[context objectWithID: objectID];
    if( history) {
        history.show = @(NO);
        [context deleteObject: history];
        /* save context */
        [self saveContext:context];
    }
}

- (BOOL) hasCachedHistory {
    NSUInteger rowsCount = 0;
    NSError *error = nil;
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kCallHistoryTypeEntityName inManagedObjectContext:context];
    fetchRequest.entity = entityDescription;
    rowsCount = [context countForFetchRequest:fetchRequest error:&error];
    
    if(error)
        DDLogDebug(@"%@", [error localizedDescription]);
    
    return rowsCount != 0;
}

#pragma mark - Conversations

- (void) resetConversations
{
    NSError * error = nil;
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kConversationTypeEntityName inManagedObjectContext:context];
    NSArray * conversations = [context executeFetchRequest:fetchRequest error:&error ];
    if( error == nil)
    {
        for( id c in conversations)
        {
            [context deleteObject: c];
        }
        /* save context */
        if([self saveContext:context]){
            [[NSNotificationCenter defaultCenter] postNotificationName: kConversationsDidChangeNotification object: nil];
        }
    }
}

- (void) removeConversation: (NSManagedObjectID *) objectID
{
    ConversationType * conversation;
    // NSError * error = nil;
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    conversation = (ConversationType *)[context objectWithID: objectID];
    if( conversation)
    {
        [context deleteObject: conversation];
        /* save context */
        if([self saveContext:context]){
            [[NSNotificationCenter defaultCenter] postNotificationName: kConversationsDidChangeNotification object: nil];
        }
    }
}

- (BOOL) conversationIsExisting: (NSString *) impp
{
    NSError * error;
    ParsedUri * p = [impp parseUri];
    NSString * uri = [p withoutDisplayName];
    
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kConversationTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"impp == %@", uri];
    if( [[[DBManager sharedManager] moc] countForFetchRequest: fetchRequest error: &error])
        return YES;
    return NO;
}

- (ConversationType *) conversationFindOrCreate: (NSString *) impp {
    
    if (isDebug){
        DDLogError(@"DataBase:conversationFindOrCreate:impp-> %@",impp);
        NSAssert( impp, nil);
    }else if (!impp.length) {
        return nil;
    }
    
    NSError * error = nil;
    ParsedUri * p = [impp parseUri];
    NSString * uri = [p withoutDisplayName];
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kConversationTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"impp == %@", uri];
    
    NSArray * result = [[[DBManager sharedManager] moc] executeFetchRequest: fetchRequest error: &error];
    if (error) {
        DDLogError(@"conversationFindOrCreate error : %@",[error userInfo]);
    }
    if( [result count] == 0)
    {
        DDLogDebug(@"Creating CONVERSATION entity for %@", uri);
        ConversationType * item = [NSEntityDescription insertNewObjectForEntityForName: kConversationTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
        item.impp = uri;
        item.lastModified = [NSDate date];
        if([self saveContext:[[DBManager sharedManager] moc]]){
            [[NSNotificationCenter defaultCenter] postNotificationName: kConversationsDidChangeNotification object: nil];
        }
        return item;
    }
    else
    {
        NSAssert( [result count] == 1, @"Multiple conversations for impp: %@", impp);
        return (ConversationType *)[result firstObject];
    }
}

#pragma mark - Conversations: Messages
- (void) addIncomingMessage: (NSString *) text remoteContact: (NSString *) impp
{
    //NSError * error;
    ConversationType * conversation = [self conversationFindOrCreate: impp];
    if( conversation )
    {
        MessageType * message = [NSEntityDescription insertNewObjectForEntityForName: kMessageTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
        [[DBAdapter sharedAdapter] fillMessageType:message withText:text conversation:conversation andStatus:YES];
        [self saveContext:[[DBManager sharedManager] moc]];
    }
}
- (void) addFailedMessage:  (NSString *) text remoteContact: (NSString *) impp
{
    //NSError * error;
    ConversationType * conversation = [self conversationFindOrCreate: impp];
    if( conversation )
    {
        MessageType * message = [NSEntityDescription insertNewObjectForEntityForName: kMessageTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
        [[DBAdapter sharedAdapter] fillMessageType:message withText:text conversation:conversation andStatus:NO];
        [self saveContext:[[DBManager sharedManager] moc]];
        
    }
}
- (void) addOutgoingMessage: (NSString *) text remoteContact: (NSString *) impp msgID: (uint32_t) msgID
{
    //NSError * error;
    ConversationType * conversation = [self conversationFindOrCreate: impp];
    if( conversation )
    {
        MessageType * message = [NSEntityDescription insertNewObjectForEntityForName: kMessageTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
        [[DBAdapter sharedAdapter] fillOutgoingMessage:message withText:text conversation:conversation andMessageID:msgID];
        [self saveContext:[[DBManager sharedManager] moc]];
        
    }
}

#pragma mark - Contacts
- (Vcard *) findNumberByUri:(NSString *)uri {
    NSError *error = nil;
    Vcard *vcard = nil;
    NSManagedObjectContext * context = _moc;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kNumberTypeEntityName
                                                         inManagedObjectContext:context];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"uri == %@ ", uri];
    fetchRequest.entity = entityDescription;
    fetchRequest.predicate = predicate;
    NSArray *result = [context executeFetchRequest:fetchRequest error:&error];
    
    NumberType *num = nil;
    if ([result count]) {
        num = (NumberType *)[result firstObject];
        vcard = num.contact;
    }
    
    if (!vcard) {
        vcard = [self findNumberByUriToParser:[[Tools shared] scannerPhone:uri]];
    }
    
    return vcard;
}

- (Vcard *) findNumberByUriToParser:(NSString *)uri {
    NSError *error = nil;
    Vcard *vcard = nil;
    NSManagedObjectContext * context = _moc;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kNumberTypeEntityName
                                                         inManagedObjectContext:context];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"searchUri == %@ ", uri];
    fetchRequest.entity = entityDescription;
    fetchRequest.predicate = predicate;
    NSArray *result = [context executeFetchRequest:fetchRequest error:&error];
    
    if ([result count]) {
        NumberType *num = (NumberType *)[result firstObject];
        vcard = num.contact;
    }
    
    return vcard;
}

- (NumberType *) findNumberUri:(NSString *)uri {
    NSError *error = nil;
    NumberType *num = nil;
    NSManagedObjectContext * context = _moc;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kNumberTypeEntityName
                                                         inManagedObjectContext:context];
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"uri == %@ ", uri];
    fetchRequest.entity = entityDescription;
    fetchRequest.predicate = predicate;
    NSArray *result = [context executeFetchRequest:fetchRequest error:&error];
    
    if ([result count]) {
        num = (NumberType *)[result firstObject];
    }
    
    return num;
}

- (void) resetContacts {
    
    NSError *error = nil;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:kVcardEntityName inManagedObjectContext:_moc];
    NSPredicate * predicate = [NSPredicate predicateWithFormat:@"isLocal==NO OR presence==YES"];
    fetchRequest.predicate = predicate;
    fetchRequest.entity = entityDescription;
    NSArray *array = [_moc executeFetchRequest:fetchRequest error:&error];
    
    for (Vcard * object in array) {
        if ([object.presence boolValue]){
            DDLogDebug(@"Vcard - %@ -> %@",object.fullName,[object.presence boolValue] ?@"Yes":@"NO");
            object.presence = @(NO);
            [[NSNotificationCenter defaultCenter] postNotificationName: kContactPresenceDidChangeNotification object: object.objectID];
        }
    }
    
    for (Vcard * object in array) {
        [_moc deleteObject:object];
    }
    
    if ([self saveContext:_moc]) {
        NSDictionary *dic = @{@"reset":@YES};
        [[NSNotificationCenter defaultCenter] postNotificationName: kContactsDidChangeNotification object:dic];
    }
    
    // [self.mobileContacts queryContacts];
    //[[NSNotificationCenter defaultCenter] postNotificationName: kContactsDidChangeNotification object: nil];
}

#pragma mark - account
- (BOOL) addAccount:(NSDictionary *)accountDic {
    if ([self checkAccount]) {
        int i = 0;
        for (AccountSIP *account in [self accounts]) {
            DDLogDebug(@"account %@ id",account);
            //   if ([self checkAccount])
            [self accountDelete:account];
            i++;
        }
    }
    
    AccountSIP * acc = (AccountSIP *) [NSEntityDescription insertNewObjectForEntityForName:kAccountSIPEntityName
                                                                    inManagedObjectContext:[[DBManager sharedManager] moc]];
    
    [[DBAdapter sharedAdapter] fillAccountSIP:acc fromDictionary:accountDic];
    
    if (self.accountSIP.hostname.length &&
        self.accountSIP.password.length &&
        self.accountSIP.username.length &&
        [self saveContext:_moc]){
        dispatch_async(dispatch_get_main_queue(), ^{
            NSNumber *status_code =  @0;
            NSDictionary *accDictionary = @{kAccountDictionaryIsAuthorized:status_code};
            [[NSNotificationCenter defaultCenter] postNotificationName:kNotificationAccountStatusDidChange
                                                                object:accDictionary];
        });
        return  YES;
    }else{
        return  NO;
    }
}

// private
- (BOOL) checkAccount {
    
    DDLogDebug(@"\n\n  %@ \n \n ", NSStringFromSelector(_cmd));
    
    NSError *error = nil;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entityDescription = [NSEntityDescription entityForName:@"AccountSIP" inManagedObjectContext:[[DBManager sharedManager] moc]];
    fetchRequest.entity = entityDescription;
    NSArray *array = [[[DBManager sharedManager] moc] executeFetchRequest:fetchRequest error:&error];
    if(error)
        DDLogDebug(@"%@", [error localizedDescription]);
    AccountSIP *account = [array firstObject];
    if (account.hostname.length &&
        account.password.length &&
        account.username.length ){
        NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
        [def setBool:YES forKey:kWelcom];
        [def synchronize];
        //[[NSNotificationCenter defaultCenter] postNotificationName:kStartingVoipEngine object:nil];
        return YES;
    }else{
        NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
        [def setBool:NO forKey:kWelcom];
        [def synchronize];
        return NO;
    }
}

//private
- (void) accountDelete:(AccountSIP *)acc {
    NSError *error = nil;
    
    if( [[[DBManager sharedManager] moc] existingObjectWithID: acc.objectID error:&error]){
        [[NSNotificationCenter defaultCenter] postNotificationName: kNotificationAccountDelete object: acc];
        
        if (error)
            DDLogDebug(@"\n accountDelete error : %@  \n", error.localizedDescription);
        [[[DBManager sharedManager] moc] deleteObject:acc];
        [self saveContext:_moc];
    }
}

#pragma mark - Util
- (NSSet *) imppForSearchString: (NSString * ) searchString
{
    NSManagedObjectContext * context = [[DBManager sharedManager] moc];
    
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName: kIndividualTypeEntityName inManagedObjectContext: context];
    [fetchRequest setEntity:entity];
    
    // Specify criteria for filtering which objects to fetch
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"imppUri!=nil AND (fn CONTAINS[cd] %@)", searchString];
    [fetchRequest setPredicate:predicate];
    
    NSError *error = nil;
    NSMutableSet * set = [NSMutableSet new];
#if 0
    [fetchRequest setResultType:NSDictionaryResultType];
    [fetchRequest setReturnsDistinctResults: YES];
    [fetchRequest setPropertiesToFetch:@[@"imppUri"]];
    NSArray *fetchedObjects = [context executeFetchRequest:fetchRequest error:&error];
    
    for( NSDictionary * obj in fetchedObjects )
    {
        NSString * impp = obj[ @"imppUri" ];
        if( impp) [set addObject: impp];
    }
#else
    NSArray *fetchedObjects = [context executeFetchRequest:fetchRequest error:&error];
    for( IndividualType * vcard in fetchedObjects)
    {
        if( vcard.imppUri)
            [set addObject: vcard.imppUri];
    }
#endif
    DDLogDebug(@"imppForSearchString set -> %@",set);
    return set;
}

#pragma mark - Save
- (BOOL) saveContext: (NSManagedObjectContext *) managedObjectContext {
    if (managedObjectContext != nil) {
        NSError *error = nil;
        if ([managedObjectContext hasChanges] && ![managedObjectContext save:&error]) {
            // Replace this implementation with code to handle the error appropriately.
            //abort();// causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            if (error != nil) {
                DDLogDebug(@"DBManager saveContext has thrown an error: %@", error.localizedDescription);
            }
            
            return NO;
        }
    }
    
    return YES;

}

#pragma mark - Contacts
- (void) parseContactWithContact:(CNContact *)contact inObjectID:(NSManagedObjectID *)objectID {
    
    NSManagedObjectContext *context = self.moc;
    
    NSArray *keyArray = [NSArray arrayWithObject:@"iOSLegacyIdentifier"];
    NSDictionary *dic  = [contact dictionaryWithValuesForKeys:keyArray];
    int recordID = [[dic objectForKey:@"iOSLegacyIdentifier"] intValue];
    NSString * identifier = contact.identifier;
    NSString * firstName =  contact.givenName;
    NSString * lastName  =  contact.familyName;
    NSString * fullName = [firstName length] ?
    [NSString stringWithFormat:@"%@ %@", contact.givenName, contact.familyName] :
    [NSString stringWithFormat:@"%@",contact.familyName];
    NSString * organization = contact.organizationName ;
    if(![fullName length] && [organization length]){
        fullName = organization;
    }
    NSArray * contactPhones = [[contact.phoneNumbers valueForKey:@"value"] valueForKey:@"digits"];
    NSData  * imageData = contact.imageData;
    NSData  * thumbnailImageData = contact.thumbnailImageData;
    NSMutableSet *updatedNumbers = [NSMutableSet new];
    
    IndividualType * vcard = nil;
    if (objectID) {
        vcard = (IndividualType *)[context objectWithID:objectID];
    }else{
        vcard = [NSEntityDescription insertNewObjectForEntityForName:kIndividualTypeEntityName
                                              inManagedObjectContext:self.moc];
    }
    
    if (vcard){
        vcard.recordID = @(recordID);
        vcard.identifier = identifier;
        vcard.categories = kMobileContactType;
        int indexLabel = 0;
        for (NSString *phone in contactPhones) {
            
            NSString *uri = [NSString stringWithFormat:@"tel:%@",phone];
            NumberType * number = [DBAdapter.sharedAdapter findOrCreateNumberWithURI:uri inSet: vcard.tels];
            if (number){
                
                if(![fullName length]){
                    fullName = [[Tools shared] phoneFormat:uri];
                }
                
                CNLabeledValue *phoneNumberValue = [contact.phoneNumbers objectAtIndex:indexLabel];
                NSString *label = phoneNumberValue.label;
                label = [CNLabeledValue localizedStringForLabel:label];
                // DDLogDebug(@"Phone Label: %@",label); //Logs value like _$!<Home>!$_
                
                number.schema = kSchemeTel;
                number.searchUri = [[Tools shared] scannerPhone:uri];
                number.uri = uri;
                number.type = [label length] ? label : kPhoneTypeVoice;
                number.contact = vcard;
                [updatedNumbers addObject: number];
            }
        }
        
        NSArray *urlAddresses = contact.urlAddresses;
        for (CNLabeledValue *object in urlAddresses) {
            DDLogDebug(@"urlAddresses: %@", object);
            
            NSString *url = [object valueForKey:@"value"];
            if ([url hasPrefix:@"http://"]) {
                url = [url stringByReplacingOccurrencesOfString:@"http://" withString:@""];
            }else  if ([url hasPrefix:@"https://"]) {
                url = [url stringByReplacingOccurrencesOfString:@"https://" withString:@""];
            }else if ([url hasPrefix:@"sip:"]) {
                url = [url stringByReplacingOccurrencesOfString:@"sip://" withString:@""];
            }
            
            NSArray *sipArray = [url componentsSeparatedByString:@"@"];
            if (sipArray.count == 2) {
                DDLogDebug(@"url: %@", url);
                NumberType *number = [DBAdapter.sharedAdapter findOrCreateNumberWithURI:url inSet: vcard.tels];
                if (number) {
                    number.schema = kSchemeSip;
                    number.searchUri = url;
                    number.uri = [url hasPrefix:@"sip:"] ? url : [NSString stringWithFormat:@"sip:%@", url];
                    number.type = @"SIP URI";
                    number.contact = vcard;
                    // vcard.imppUri = [url hasPrefix:@"sip:"] ? url : [NSString stringWithFormat:@"sip:%@", url];
                    
                    [updatedNumbers addObject: number];
                }
            }
        }
        
        /**  get user avatar **/
        UIImage *image = [UIImage imageWithData:imageData];
        if (image) {
            vcard.imageData = imageData;
            vcard.thumbnailImageData = thumbnailImageData;
        }
        
        vcard.uid = identifier;
        vcard.kind = kVcardKindIndividual;
        vcard.firstName = firstName;
        vcard.lastName = lastName;
        vcard.fullName = fullName;
        vcard.searchName = [fullName lowercaseString];
        vcard.tels = updatedNumbers;
        vcard.updateDate = [NSDate date];
        
    }
    
    if ([self saveContext:self.moc]){
        DDLogDebug(@"Contact update");
        dispatch_async(dispatch_get_main_queue(), ^{
            [NSNotificationCenter.defaultCenter postNotificationName:kContactsDidChangeNotification object:nil];
        });
    }
}

- (BOOL) parseContactWithContact:(CNContact *)contact {
    NSError *error = nil;
    NSManagedObjectContext *context = self.moc;
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext:context];
    fetchRequest.predicate = [ NSPredicate predicateWithFormat:@"identifier == %@", contact.identifier];
    NSArray *result = [context executeFetchRequest:fetchRequest error:&error];
    if (error) {
        DDLogDebug(@"Error -> %@", [error localizedDescription]);
        return NO;
    }else if ([result count]){
        IndividualType * object = [result firstObject];
        [self parseContactWithContact:contact inObjectID:object.objectID];
        return YES;
    }else{
        return NO;
    }
}

- (NSManagedObjectID *) setPresence: (BOOL) wantsPresence vcard: (NSManagedObjectID *) objectID {
    
    IndividualType * volatileObject = (IndividualType *)[self.moc objectWithID: objectID];
    if(volatileObject) {
        volatileObject.presence = @(wantsPresence);
        
        if([self saveContext:self.moc]){
            dispatch_async(dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName: kContactsDidChangeNotification object: nil];
                [[NSNotificationCenter defaultCenter] postNotificationName: kContactPresenceDidChangeNotification object: objectID];
            });
        }
    }
    
    return objectID;
}

- (NSManagedObjectID *) setFavorite: (BOOL) isFavorite vcard: (NSManagedObjectID *) objectID {
    IndividualType * volatileObject = (IndividualType *)[self.moc objectWithID: objectID];
    if( volatileObject){
        volatileObject.favorite = @(isFavorite);
        
        if([self saveContext:self.moc]){
            dispatch_async(dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName: kContactsDidChangeNotification object: nil];
            });
        }
    }
    return objectID;
}

- (NumberType *) numberForUri: (NSString *) searchURI
{
    @try {
        ParsedUri * parsed = [searchURI parseUri];
        
        NSFetchRequest * fetchRequest = [NSFetchRequest new];
        
        // result array
        NSArray * fetchedObjects;
        NSError * error;
        
        fetchRequest.entity = [NSEntityDescription entityForName: kNumberTypeEntityName inManagedObjectContext: self.moc];
        fetchRequest.predicate = [NSPredicate predicateWithFormat:@"uri==[cd]%@", searchURI];
        fetchedObjects = [self.moc executeFetchRequest: fetchRequest error: &error];
        
        if (![fetchedObjects count]) {
            // remove sip prefix from searchUri
            // otherwise it'll break parsing in callkit
            if ([searchURI hasPrefix:@"sip:"]) {
                searchURI = [searchURI stringByReplacingOccurrencesOfString:@"sip:" withString:@""];
            }
            
            fetchRequest.entity = [NSEntityDescription entityForName: kNumberTypeEntityName inManagedObjectContext: self.moc];
            fetchRequest.predicate = [NSPredicate predicateWithFormat:@"uri==[cd]%@", searchURI]; //parsed.withoutDisplayName]; /* find AOR */
            fetchedObjects = [self.moc executeFetchRequest: fetchRequest error: &error];
        }
        
        if( error)
        {
            DDLogDebug(@"numberForUri: fetch error: %@", error.debugDescription);
        }
        if( ![fetchedObjects count])
        {
            if( parsed)
            {
                NSString * digits = [parsed.username strippedDigits];
                if( [digits length] >= 10) /* check if the number is tel with 10 or more digits */
                {
                    NSString * input = [digits substringFromIndex: (digits.length - 10)];
                    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"uri ENDSWITH %@", input];
                    fetchedObjects = [self.moc executeFetchRequest: fetchRequest error: &error];
                    if( error){
                        DDLogDebug(@"numberForUri: fetch error: %@", error.debugDescription);
                    }
                }
            }
        }
        return [fetchedObjects firstObject];
    }
    @catch(NSException* ex) {
        return nil;
    }
}

- (Vcard *) vcardForUri: (NSString *) uri
{
    NumberType * number = [self numberForUri: uri];
    return number.contact;
}

- (IndividualType *) individualForImpp: (NSString *) impp
{
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName: kIndividualTypeEntityName inManagedObjectContext: self.moc];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"imppUri==%@", impp];
    NSError * error;
    NSArray * fetchedObjects = [self.moc executeFetchRequest: fetchRequest error: &error];
    if( error)
    {
        DDLogDebug(@"individualForImpp: fetch error: %@", error.debugDescription);
    }
    return (IndividualType *) [fetchedObjects firstObject];
}

- (NSSet *) imppURIs
{
    NSMutableSet * set = [NSMutableSet new];

    NSArray * vcards = [self vcardsFromContext: self.moc];
    for( IndividualType * vcard in vcards){
        if( vcard.imppUri && [vcard.presence boolValue]){
            [set addObject: vcard.imppUri];
        }
    }
    return set;
}

@end
