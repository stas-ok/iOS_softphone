//
//  DeviceCNContacts.m
//
//  Created by Stas Okunskiy on 27.12.16.
//  Copyright © 2016 Stas Okunskiy. All rights reserved.
//

#import "LocalContactsManager.h"

static NSMutableArray * sendContacts;
static NSMutableArray * deleteArray;


@interface LocalContactsManager (){
    NSMutableArray * phones;
    NSMutableArray *contacts;
    NSInteger attempts;
}

@end

@implementation LocalContactsManager

 static BOOL isGranted = NO;

+ (LocalContactsManager *) shared {
    
    static dispatch_once_t onceToken = 0;
    __strong static id _sharedObject = nil;
    dispatch_once(&onceToken, ^{
        _sharedObject = [[LocalContactsManager alloc] init];
    });
    return _sharedObject;
}

- (instancetype)init {
    self = [super init];
    if (self) {

    }
    return self;
}


- (void) addLisener{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(contactsChange:)
                                                 name:CNContactStoreDidChangeNotification
                                               object:nil];
}

- (void) removeLisener {
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:CNContactStoreDidChangeNotification
                                                  object:nil];
}

-(void) contactsChange:(NSNotification *) note{
    
    [self removeLisener];
    
    // NSDictionary *dict = note.userInfo;
    // DDLogDebug(@"Change in contacts:\n\n %@\n\n", note);
    if (![Tools.shared isBusy]) {
        [Tools.shared setBusy:YES];
        // DDLogDebug(@"\n\n Query CNContacts :Get update contact \n\n ");
        dispatch_queue_t request_queue = dispatch_queue_create("ru.rt.softphone.queryCNContacts", NULL);
        dispatch_async(request_queue, ^{
            [self requestContact:isGranted];
        });
       
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
//                (int64_t)(5 * NSEC_PER_SEC)),
//                       request_queue, ^{
//            [[DeviceCNContacts share] queryContacts:YES];
//        });
    }else{
         DDLogDebug(@"\n\n Query CNContacts :No update contact \n\n ");
    }
}

- (void) requestContact:(BOOL)granted {
    DDLogDebug(@"\n\n Query CNContacts : granted ->%@ \n\n", granted ?@"Yes":@"No");
    isGranted = [[NSUserDefaults standardUserDefaults] boolForKey:@"ContactGranted"];
    if (isGranted != granted) {
        isGranted = granted;
    }
    [self preparingContacts:isGranted];
}

- (void) preparingContacts:(BOOL) granted {
    if (granted) {
        NSPersistentStoreCoordinator *mainThreadContextStoreCoordinator = [[DBManager sharedManager].moc persistentStoreCoordinator];
        
        // Create a new managed object context
        // Set its persistent store coordinator
        _context = [[NSManagedObjectContext alloc] initWithConcurrencyType:NSPrivateQueueConcurrencyType];
        [_context setPersistentStoreCoordinator:mainThreadContextStoreCoordinator];
        
        // Register for context save changes notification
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(changes:)
                                                     name:NSManagedObjectContextDidSaveNotification
                                                   object:_context];
        
        NSUserDefaults *def =[NSUserDefaults standardUserDefaults];
        attempts = [def integerForKey:@"AttemptsSync"];
        
        if(granted){
            [self getAllContact];
        }else{
            dispatch_async(dispatch_get_main_queue(), ^{
                [[DBManager sharedManager] resetContacts];
                // [[AppDelegate shared].database clearAndGetDomainCustomers];
            });
        }
    }
}

- (void) changes:(NSNotification*)notification {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[DBManager sharedManager].moc mergeChangesFromContextDidSaveNotification:notification];
        [[NSNotificationCenter defaultCenter] postNotificationName:kContactsDidChangeNotification object:nil];
        self->_dateModification = nil;

    });
    _fetchedVcard = nil;
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:NSManagedObjectContextDidSaveNotification
                                                  object:_context];
}

-(void) getAllContact {

   // [self removeRecordsFromContext];
    sendContacts = nil;
    
    contacts = nil;
    _dateModification = nil;
    
    
    if([CNContactStore class]) {
        //iOS 9 or later
        NSError* contactError = nil;
        CNContactStore* addressBook = [[CNContactStore alloc]init];
        
        [addressBook containersMatchingPredicate:[CNContainer predicateForContainersWithIdentifiers:@[addressBook.defaultContainerIdentifier]] error:&contactError];
        NSArray * keysToFetch =@[
                                 CNContactIdentifierKey,
                                 CNContactImageDataKey,
                                 CNContactThumbnailImageDataKey,
                                 CNContactImageDataAvailableKey,
                                 CNContactOrganizationNameKey ,
                                 CNContactJobTitleKey,
                                 CNContactTypeKey,
                                 CNContactPhoneNumbersKey,
                                 CNContactMiddleNameKey,
                                 CNContactFamilyNameKey,
                                 CNContactGivenNameKey,
                                 CNContactUrlAddressesKey,
                                 CNContactInstantMessageAddressesKey,
                                 CNContactPostalAddressesKey,
                                 CNContactSocialProfilesKey
                                 ];
        
        CNContactFetchRequest * request = [[CNContactFetchRequest alloc] initWithKeysToFetch:keysToFetch];
        
        BOOL success = [addressBook enumerateContactsWithFetchRequest:request
                                                                error:&contactError
                                                           usingBlock:^(CNContact * __nonnull contact, BOOL * __nonnull stop){
            [self parseContactWithContact:contact inContext:self.context];
                                                               
        }];
    
        if (contactError) {
             DDLogDebug(@"\n CNContact \n %@ -> error: %@\n\n",NSStringFromSelector(_cmd), [contactError localizedDescription]);
        }else{
             DDLogDebug(@"\n CNContactStore -> %@ -> success: %i \n\n",NSStringFromSelector(_cmd), success);
            if (success) {
                NSArray *syncContact = [self recordsFromContext];
                deleteArray = [NSMutableArray new];
                
                for (IndividualType *vcard in syncContact) {
                    if (!vcard.isSync.boolValue) {
                         DDLogDebug(@"delete: %@",vcard.recordID);
                        [deleteArray addObject:vcard];
                        [self.context deleteObject:vcard];
                    }else{
                        vcard.isSync = @(NO);
                    }
                }
                if ([self saveContext:self.context]){
                    // DDLogDebug(@"\n\r Did save context \n\n");
                     DDLogDebug(@"\n\r insert \n syncContact -> %lu \n notSync -> %lu \n",(unsigned long)syncContact.count, (unsigned long)deleteArray.count);
                }
                
                _context = nil;
                dispatch_async(dispatch_get_main_queue(), ^{
                    [NSNotificationCenter.defaultCenter postNotificationName:kUpdateContact object:nil];
                });
                

                [Tools.shared setBusy:NO];
                [self addLisener];
                
            }
        }
    }
}

- (BOOL) saveContext: (NSManagedObjectContext *) managedObjectContext {
    if (managedObjectContext != nil) {
        NSError *error = nil;
        if ([managedObjectContext hasChanges] && ![managedObjectContext save:&error]) {
            // Replace this implementation with code to handle the error appropriately.
             DDLogDebug(@"Unresolved error %@, %@", error, [error userInfo]);
            if (isDebug) {
                abort(); // causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
            }
        }
    }
    return YES;
}

- (NSDate *) dateModification {
    if (!_dateModification){
        _dateModification = [NSDate date];
        // DDLogDebug(@"\n\n Query CNContacts : date ->%@", _dateModification);
    }
    return _dateModification;
}

- (NSFetchedResultsController *) fetchedVcard {
    
    if (_fetchedVcard != nil){
        return _fetchedVcard;
    }
    
    // DDLogDebug(@"\n\n init fetchedVcard -> %@  \n\n ", NSStringFromSelector(_cmd));
    NSManagedObjectContext *context = self.context;
    NSFetchRequest *fetchRequest = [[NSFetchRequest alloc] init];
    NSEntityDescription *entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext:context];
    [fetchRequest setEntity:entity];
    
    NSSortDescriptor *sortDescriptor = [[NSSortDescriptor alloc] initWithKey:@"updateDate" ascending:YES];
    [fetchRequest setSortDescriptors:[NSArray arrayWithObjects:sortDescriptor, nil]];
    
    _fetchedVcard = [[NSFetchedResultsController alloc] initWithFetchRequest:fetchRequest
                                                        managedObjectContext:context
                                                          sectionNameKeyPath:nil
                                                                   cacheName:nil];
    return _fetchedVcard;
}

- (IndividualType *) findOrCreateVcardWithRecordID:(NSNumber *)recordID contactType:(NSString *)type inContext:(NSManagedObjectContext *)context {
    
    self.fetchedVcard.fetchRequest.predicate =
    [NSPredicate predicateWithFormat:@"recordID == %@ AND (%@ in categories)", recordID, type];
    
    NSError * error = nil;
    if (![self.fetchedVcard performFetch:&error]) {
        DDLogDebug(@" all Unresolved error %@, %@", error, [error userInfo]);
       if (isDebug) abort();
    }
    
    IndividualType *vcard = [self.fetchedVcard.fetchedObjects lastObject];
    
    if (!vcard){
        vcard = [NSEntityDescription insertNewObjectForEntityForName:kIndividualTypeEntityName
                                              inManagedObjectContext:context];
    }
    
    return vcard;
}

- (void) parseContactWithContact:(CNContact *)contact inContext:(NSManagedObjectContext *)context {
    
    NSArray* urlAddresses = contact.urlAddresses;
    NSArray* contactPhoneNumbers = [[contact.phoneNumbers valueForKey:@"value"] valueForKey:@"digits"];

    NSMutableSet *updatedNumbers = [NSMutableSet new];
    
    if ([[contact givenName] hasPrefix:@"Rtff"]) {
        NSLog(@"%@", contact.givenName);
    }
    
    NSMutableArray* contactPhones = [[NSMutableArray alloc] init];
    
    // Remove empty phones from collection
    for (NSString* phone in contactPhoneNumbers) {
        if (phone.length > 0) {
            [contactPhones addObject:phone];
        }
    }
    
    if ([contactPhones count] || [urlAddresses count] ){
        
        IndividualType * vcard = nil;

        NSArray *keyArray = [NSArray arrayWithObject:@"iOSLegacyIdentifier"];
        NSDictionary *dic  = [contact dictionaryWithValuesForKeys:keyArray];
        int recordID = [[dic objectForKey:@"iOSLegacyIdentifier"] intValue];
        
        vcard = [self findOrCreateVcardWithRecordID:@(recordID) contactType:kMobileContactType inContext:context];
        
        if (vcard){
            
            [self fillVCardWithData:vcard fromCNContact:contact withRecordId:recordID];

            for (NSString *phone in contactPhones) {
                NSString *uri = [NSString stringWithFormat:@"tel:%@",phone];
                NumberType * number = [self findOrCreateNumberWithURI:uri inSet: vcard inContext:context];
                [self fillTelNumberWithData:number fromCNContact:contact forVCard:vcard withUri:uri];
                [updatedNumbers addObject: number];
            }
            // end of phones

            for (CNLabeledValue *object in urlAddresses) {
            //    // DDLogDebug(@"urlAddresses: %@", object);
                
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
                    //// DDLogDebug(@"url: %@", url);
                    NumberType *number = [self findOrCreateNumberWithURI:url inSet: vcard inContext:context];
                    if (number) {
                        number.schema = kSchemeSip;
                        number.searchUri = url;
                        
                        number.uri =  [url hasPrefix:@"sip:"] ? url : [NSString stringWithFormat:@"sip:%@", url];
                        
                        number.type = kSipLabelType;// 
                        number.contact = vcard;
                        //vcard.imppUri = [NSString stringWithFormat:@"sip:%@", url];

                        [updatedNumbers addObject: number];
                    }
                }
            }

            vcard.tels = updatedNumbers;
            vcard.updateDate = self.dateModification;
        }
    }
    /** end phone count **/
}

- (void) fillVCardWithData: (IndividualType*) vcard fromCNContact: (CNContact*) contact withRecordId:(int)recordID {
    
    NSString * identifier = contact.identifier;
    
    vcard.recordID = @(recordID);
    vcard.identifier = identifier;
    vcard.categories = kMobileContactType;
    
    NSString * firstName =  contact.givenName;
    NSString * lastName  =  contact.familyName;
    NSString * fullName = [firstName length] ?
    [NSString stringWithFormat:@"%@ %@", contact.givenName, contact.familyName] :
    [NSString stringWithFormat:@"%@",contact.familyName];
    NSString * organization = contact.organizationName;
    NSData  * imageData = contact.imageData;
    NSData  * thumbnailImageData = contact.thumbnailImageData;
    
    if(![fullName length] && organization && [organization length]){
        fullName = organization;
    }
    
    /* overhead */
    NSString *firstChar = [self checkName:fullName];
    
    if (!firstChar.length){
        if (![organization isEqualToString:@""] && [firstChar isEqualToString:@""]){
            firstChar = [[organization substringToIndex:1] uppercaseString];
            if (![fullName length]) fullName = organization;
        }else if ([firstChar isEqualToString:@""]){
//            firstChar = [contactPhones firstObject]; // ? Invalid cast
        }
    }
    
    /**  get user avatar **/
    UIImage *image = [UIImage imageWithData:imageData];
    if (image) {
        vcard.imageData = imageData;
        vcard.thumbnailImageData = thumbnailImageData;
    }
    
    if ([firstChar length]>1){
        firstChar = [[firstChar substringToIndex:1] uppercaseString];
    }
    
    if (!firstChar.length) {
        // DDLogDebug(@"No firstChar in %@", fullName);
    }else if (firstChar.length == 0){
        // DDLogDebug(@"No firstChar in %@", fullName);
    }else{
        // // DDLogDebug(@" firstChar %@ in %@ recordID %d", firstChar, fullName, recordID);
    }
    
    vcard.uid = identifier;
    vcard.kind = kVcardKindIndividual;
    vcard.firstName = firstName;
    vcard.lastName = lastName;
    vcard.fullName = fullName;
    vcard.searchName = [fullName lowercaseString];
    vcard.organization = organization;
    vcard.isSync = @YES;
    vcard.overhead = [firstChar capitalizedString];
}

- (void) fillTelNumberWithData: (NumberType*) number fromCNContact:(CNContact *)contact forVCard:(Vcard *)vcard withUri:(NSString *)uri {
    if (number){
        if(![vcard.fullName length]){
            vcard.fullName = [[Tools shared] phoneFormat:uri];
        }
        
        CNLabeledValue *phoneNumberValue = [contact.phoneNumbers objectAtIndex:0];
        NSString *label = phoneNumberValue.label;
        label = [CNLabeledValue localizedStringForLabel:label];
        // // DDLogDebug(@"Phone Label: %@",label); //Logs value like _$!<Home>!$_
        NSString *searchUri = [[Tools shared] scannerPhone:uri];
        number.schema = kSchemeTel;
        number.searchUri = searchUri;
        number.uri = uri;
        number.type = [label length] ? label : kPhoneTypeVoice;
        number.contact = vcard;
    }
}

- (BOOL) checkIfContactIsUniqueWithUID: (NSString*) uid andRecordID: (int) recordID {
    NSFetchRequest * request = [NSFetchRequest new];
    
    request.entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext: [[DBManager sharedManager] moc]];
    request.predicate = [NSPredicate predicateWithFormat:@"uid == %@ AND recordID != %d", uid, recordID];
    
    NSError *error = nil;
    NSArray *results = [self.context executeFetchRequest:request error:&error];
    if (!results) {
        NSLog(@"Error fetching vcard objects: %@\n%@", [error localizedDescription], [error userInfo]);
        abort();
    }
    
    if (results.count > 0) {
        return NO;
    }
    else {
        return YES;
    }
}

- (NSString *) applicationDocumentsDirectory{
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *basePath = ([paths count] > 0) ? [paths objectAtIndex:0] : nil;
    return basePath;
}


- (NumberType *) findOrCreateNumberWithURI:(NSString *)uri  inSet:(Vcard *)vcard/*(NSSet *)numbers*/ inContext:(NSManagedObjectContext *)context {
    
    for( NumberType * number in vcard.tels) {
        if( [number.uri isEqualToString: uri]){
            number.update = self.dateModification;
            return number;
        }
    }
    
    NumberType * number = [NSEntityDescription insertNewObjectForEntityForName:kNumberTypeEntityName
                                                        inManagedObjectContext:self.context];
    if (number) {
        number.update = self.dateModification;
        number.contact = vcard;
    }else{
        // DDLogDebug(@"\n Not get or set ???))) number \n");
    }
    return number;
}

- (NSArray *) numbersContext {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kNumberTypeEntityName inManagedObjectContext:self.context];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"contact == %@ ", [NSNull null]];
    
    NSError * error = nil;
    NSArray * entries = [self.context executeFetchRequest:fetchRequest error:&error];
    return entries;
}


- (NSArray *) recordsNotSynchronize {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext:self.context];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"favorite == %@ AND updateDate != %@  AND (%@ in categories) ",@(NO), self.dateModification, kMobileContactType];
    
    NSError * error = nil;
    NSArray * entries = [self.context executeFetchRequest:fetchRequest error:&error];
    return entries;
}

- (NSArray *) recordsFromContext {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext:self.context];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"favorite == NO AND (%@ in categories) ", kMobileContactType];
    
    NSError * error = nil;
    NSArray * entries = [self.context executeFetchRequest:fetchRequest error:&error];
    return entries;
}

- (NSArray *) recordsOldContext {
    NSFetchRequest * fetchRequest = [NSFetchRequest new];
    fetchRequest.entity = [NSEntityDescription entityForName:kIndividualTypeEntityName inManagedObjectContext:self.context];
    fetchRequest.predicate = [NSPredicate predicateWithFormat:@"(%@ in categories)", kMobileContactType];
    
    NSError * error = nil;
    NSArray * entries = [self.context executeFetchRequest:fetchRequest error:&error];
    return entries;
}



- (void) addPhones:(NSString *)phone type:(NSString *)type favorite:(BOOL)favorite {
    
    phone = [[Tools shared] scannerPhone:phone];
    NSDictionary * dic = @{
                           @"number"  :phone,
                           @"type"    :type,
                           @"favorits":favorite ? @true : @false
                           };
    [phones addObject:dic];
    
}

- (void) addContacts:(NSNumber *)recordID fName:(NSString *)fName company:(NSString *)company {
    NSString *rID = [NSString stringWithFormat:@"%@",recordID];
    
    NSDictionary * dic = @{
                           @"id"      :rID,
                           @"name"    :fName,
                           @"company" :company,
                           @"phones"  :phones
                           };
    [sendContacts addObject:dic];
}


- (NSMutableArray *)parseAddressWithContac: (CNContact *)contact {
    NSMutableArray * addrArr = [[NSMutableArray alloc]init];
    CNPostalAddressFormatter * formatter = [[CNPostalAddressFormatter alloc]init];
    NSArray * addresses = (NSArray*)[contact.postalAddresses valueForKey:@"value"];
    if (addresses.count > 0) {
        for (CNPostalAddress* address in addresses) {
            [addrArr addObject:[formatter stringFromPostalAddress:address]];
        }
    }
    return addrArr;
}

- (NSString *) checkName:(NSString *)name {
    NSString *string = name;
    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:@"[^a-z A-Z а-я А-Я 0-9]"
                                                                           options:NSRegularExpressionAnchorsMatchLines
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:string
                                                       options:0
                                                         range:NSMakeRange(0, [string length])
                                                  withTemplate:@""];
    return result;
}

@end


/**
 
 NSArray * keysToFetch =@[CNContactNamePrefixKey,
 CNContactGivenNameKey,
 CNContactMiddleNameKey,
 CNContactFamilyNameKey,
 CNContactPreviousFamilyNameKey,
 CNContactNameSuffixKey,
 CNContactNicknameKey,
 CNContactOrganizationNameKey,
 CNContactDepartmentNameKey,
 CNContactJobTitleKey,
 CNContactPhoneticGivenNameKey,
 CNContactPhoneticMiddleNameKey,
 CNContactPhoneticFamilyNameKey,
 CNContactPhoneticOrganizationNameKey,
 CNContactBirthdayKey,
 CNContactNonGregorianBirthdayKey,
 CNContactNoteKey,
 CNContactImageDataKey,
 CNContactThumbnailImageDataKey,
 CNContactImageDataAvailableKey,
 CNContactTypeKey,
 CNContactPhoneNumbersKey,
 CNContactEmailAddressesKey,
 CNContactPostalAddressesKey,
 CNContactDatesKey,
 CNContactUrlAddressesKey,
 CNContactRelationsKey,
 CNContactSocialProfilesKey,
 CNContactInstantMessageAddressesKey];
 
 **/

