//
//  HistoryViewController.h
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import <AddressBookUI/AddressBookUI.h>
#import "HistoryCell.h"
#import "FetchedResultsManager.h"
#import "HistoryRecordTableViewCell.h"
#import "HistoryPresenter.h"
#import "HistoryCell.h"
#import "AppDelegate.h"
#import "Parsed.h"
#import "NSAttributedString+Highlighting.h"
#import "NSDate+Utilities.h"
#import "RMPhoneFormat.h"
#import <ContactsUI/ContactsUI.h>
#import "ContactDetailsViewController.h"
#import "Constants.h"

#import "Tools.h"

@interface HistoryVC : UIViewController<UITableViewDataSource,
UITableViewDelegate,
NSFetchedResultsControllerDelegate,
UIAlertViewDelegate>

@property (weak, nonatomic) IBOutlet UIView *segmentedControlView;

@end
