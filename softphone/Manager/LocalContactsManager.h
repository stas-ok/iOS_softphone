//
//  DeviceCNContacts.h
//  alle-ios
//
//  Created by Stas Okunskiy on 27.12.16.
//  Copyright © 2016 Stas Okunskiy. All rights reserved.
//

#import <CoreData/CoreData.h>
#import <Contacts/Contacts.h>
#import <Foundation/Foundation.h>
#import "AppDelegate.h"
#import "Tools.h"
#import "IndividualType.h"

@interface LocalContactsManager : NSObject

@property (nonatomic, strong) NSManagedObjectContext * context;
@property (nonatomic, strong) NSDate *dateModification;
@property (nonatomic, strong) NSFetchedResultsController *fetchedVcard;

+ (LocalContactsManager *) shared;
- (void) requestContact:(BOOL)granted;

- (void) parseContactWithContact:(CNContact *)contact inContext:(NSManagedObjectContext *)context;

@end
