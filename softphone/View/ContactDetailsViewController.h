//
//  ContactDetailsViewController.h
//  softphone
//
//  Created by Anton Shavarin on 19/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import <Contacts/Contacts.h>
#import <ContactsUI/ContactsUI.h>
#import <CoreData/CoreData.h>
#import "FetchedResultsManager.h"
#import "ContactsPresenter.h"
#import "CardProfileTableViewCell.h"
#import "HistoryRecordTableViewCell.h"
#import "HistoryPresenter.h"
#import "TablePresenter.h"
#import "GroupsTableViewCell.h"
#import "PhoneNumberTableViewCell.h"
#import "SwitcherTableViewCell.h"
#import "AddContactTableViewCell.h"
#import "SettingsPresenter.h"

NS_ASSUME_NONNULL_BEGIN

@interface ContactDetailsViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, NSFetchedResultsControllerDelegate, CNContactViewControllerDelegate, CNContactPickerDelegate>

@property (weak, nonatomic) IBOutlet UITableView *mainTableView;
@property (nonatomic, strong) NSFetchedResultsController * historyFRC;
@property (nonatomic, strong) NSManagedObjectID * objectID;
@property (nonatomic, copy) NSString * impp;

@property (nonatomic, strong) IndividualType *vcard;

@property (nonatomic, strong) NSMutableArray* latestCalls;

@property (nonatomic, strong) NSMutableArray * cellsCollection;

@end

NS_ASSUME_NONNULL_END
