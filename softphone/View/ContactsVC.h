//
//  ContactsVC.h
//  Svetaphone-ios
//
//  Created by Stas Okunskiy on 21.03.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreData/CoreData.h>
#import <ContactsUI/ContactsUI.h>
#import <CoreData/CoreData.h>
#import "SWTableViewCell.h"
#import "ContactsPresenter.h"
#import "ContactsType.h"

extern NSString * const kContactsViewControllerStoryboardID;

@interface ContactsVC : UIViewController <UITableViewDelegate,
                                            UITableViewDataSource, NSFetchedResultsControllerDelegate,
                                                SWTableViewCellDelegate, UISearchBarDelegate, UIGestureRecognizerDelegate,
                                                CNContactViewControllerDelegate, UITextViewDelegate>

@property (nonatomic) BOOL inCallMode;
@property (weak, nonatomic) IBOutlet UIView *mainView;
@property (weak, nonatomic) IBOutlet UITextView *infoTextView;

@end
