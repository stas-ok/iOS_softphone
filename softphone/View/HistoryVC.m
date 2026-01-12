//
//  HistoryViewController.m
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import "HistoryVC.h"

static NSString * const kHistoryCell = @"HistoryCell";

static NSString * const kContactType = @"ContactType";
static NSString * const kContactData = @"ContactData";


static NSString * const kContactCreateSegueStoryboardID  = @"ContactCreateSegue";
static NSString * const kContactDetailsSegueStoryboardID = @"ContactDetailsSegue";


static NSString * const kFetchedNumber = @"NumberType";
static NSString * const kFetchedDictionary = @"ContactDictionary";


@interface HistoryVC() <CNContactPickerDelegate, CNContactViewControllerDelegate> {
    NSString *choceUri;
    NSInteger selectedSegmentIndex;
}

@property (nonatomic, weak) IBOutlet UISegmentedControl * segmentedControl;
@property (nonatomic, weak) IBOutlet UITableView * tableView;
@property (nonatomic, copy) NSString * lastSelectedUri;
- (IBAction) onClick: (id) sender;
@end

@implementation HistoryVC
@synthesize segmentedControl;
@synthesize tableView;
NSMutableArray* historyRecords;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    selectedSegmentIndex = 0;
    
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    if( [[[UIDevice currentDevice] systemVersion] floatValue] >= 7.0  )
    {
        [self.segmentedControl setTintColor:[UIColor whiteColor]];
    }
    
    [[NSNotificationCenter defaultCenter] addObserver: self selector:@selector(onDatabaseUpdate:) name: kContactsDidChangeNotification object: nil];
    [[NSNotificationCenter defaultCenter] addObserver: self selector:@selector(onDatabaseUpdate:) name: UIApplicationWillEnterForegroundNotification object: nil];
    [self.tableView registerNib:[UINib nibWithNibName:@"HistoryRecordTableViewCell" bundle:nil] forCellReuseIdentifier:kHistoryCell];
    
    // Do any additional setup after loading the view.
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomain];
    
    [self presetLocalisation];
    [self presetStyle];
    
   // self.tableView.delegate
}

- (void) presetLocalisation {
    [self setTitle:NSLocalizedString(@"History", @"History")];
    [self.segmentedControl setTitle:NSLocalizedString(@"HistoryAll", @"All") forSegmentAtIndex:0];
    [self.segmentedControl setTitle:NSLocalizedString(@"HistoryIncoming", @"Inc") forSegmentAtIndex:1];
    [self.segmentedControl setTitle:NSLocalizedString(@"HistoryOutgoing", @"Out") forSegmentAtIndex:2];
    [self.segmentedControl setTitle:NSLocalizedString(@"HistoryMissed", @"Missed") forSegmentAtIndex:3];
}

- (void) presetStyle {
    self.tableView.backgroundColor = StyleApp.editControlColor;
    [self.segmentedControlView setBackgroundColor:StyleApp.navigationColor];
    // cell stlye is set in IB
}

- (void) onDatabaseUpdate: (NSNotification *) notification
{
    historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomain];
    self.segmentedControl.selectedSegmentIndex = 0;
    [self.tableView reloadData];
}

- (void)dealloc
{
  [[NSNotificationCenter defaultCenter]  removeObserver: self];
}


- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
}

-(void)viewWillAppear:(BOOL)animated
{
    if ([UIApplication sharedApplication].applicationIconBadgeNumber > 0) {
        [[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
    }
    
    [self.segmentedControl setSelectedSegmentIndex:selectedSegmentIndex];
    
    //patch wrong positioning on ios 5
    CGRect segmentedControlRect = self.segmentedControl.frame;
    segmentedControlRect.size.width = self.view.bounds.size.width - 2*segmentedControlRect.origin.x;
    self.segmentedControl.frame = segmentedControlRect;
    [super viewWillAppear:animated];
}


- (void) viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
//                                 (int64_t)(1 * NSEC_PER_SEC)),
//                   dispatch_get_main_queue(), ^{
//                       NSInteger count = [[UIApplication sharedApplication] applicationIconBadgeNumber];
//                       if (count > 0) {
//                           UITabBarItem *item = self.tabBarController.tabBar.selectedItem;
//                           [item setBadgeValue:nil];
//                           [[UIApplication sharedApplication] setApplicationIconBadgeNumber:0];
//                       }
//                   });
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}


enum {
  
  Segment_ALL = 0,
  Segment_INCOMING,
  Segment_OUTGOING,
  Segment_MISSED,
  
};

- (IBAction) onClick: (id) sender
{
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    if( sender == self.segmentedControl)
    {
        selectedSegmentIndex = self.segmentedControl.selectedSegmentIndex;
        switch( self.segmentedControl.selectedSegmentIndex)
        {
            default:
                case Segment_ALL:
                historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKey:nil];
                break;
                case Segment_INCOMING:
                historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKey:kHistoryTypeIn];
                break;
                case Segment_OUTGOING:
                historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKeys:[NSSet setWithObjects: kHistoryTypeOut,kHistoryTypeFailed, nil]];
                break;
                case Segment_MISSED:
                historyRecords = [[DBManager sharedManager] getHistoryRecordsConsideringCurrentDomainWithHistoryTypeKey:kHistoryTypeMissed];
                break;
        }
        [self.tableView reloadData];
    }
}

- (IBAction) infoButtonTap: (UIButton*) sender {
    
    if ([[[sender superview] superview] isKindOfClass:[UITableViewCell class]]) {
        UITableViewCell* cell = (UITableViewCell*) [[sender superview] superview];
        //NSDictionary * dict = [self.dataCache objectAtIndex: indexPath.row];
        
        CallHistoryType * history = (CallHistoryType *)[historyRecords objectAtIndex: cell.tag];
        // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
        NumberType * number = [DBManager.sharedManager numberForUri: history.uri];
        if (number) {
            ContactDetailsViewController *controller = [self.storyboard instantiateViewControllerWithIdentifier:@"ContactDetailsViewController"];
            
            if (controller) {
                controller.objectID = number.contact.objectID;
                [self.navigationController showViewController:controller sender:self];
            }
        }
    }
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Remove seperator inset
    if ([cell respondsToSelector:@selector(setSeparatorInset:)]) {
        [cell setSeparatorInset:UIEdgeInsetsZero];
    }
    
    // Prevent the cell from inheriting the Table View's margin settings
    if ([cell respondsToSelector:@selector(setPreservesSuperviewLayoutMargins:)]) {
        [cell setPreservesSuperviewLayoutMargins:NO];
    }
    
    // Explictly set your cell's layout margins
    if ([cell respondsToSelector:@selector(setLayoutMargins:)]) {
        [cell setLayoutMargins:UIEdgeInsetsZero];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [historyRecords count];
}

// Row display. Implementers should *always* try to reuse cells by setting each cell's reuseIdentifier and querying for available reusable cells with dequeueReusableCellWithIdentifier:
// Cell gets various attributes set automatically based on table (separators) and data source (accessory views, editing controls)

- (NSAttributedString *) highlightFirstWord : (NSString *) fullName
{
  NSArray * words = [fullName componentsSeparatedByString: @" "];
  NSMutableAttributedString * attrString = [NSMutableAttributedString new];
  NSAttributedString * space = [[NSAttributedString alloc] initWithString: @" " attributes:@{NSFontAttributeName: [UIFont fontWithName:@"HelveticaNeue" size:17.0f]}];
  for( NSString * word in words)
  {
    NSAttributedString * substring = nil;
    if( word == [words firstObject])
    {
      substring = [[NSAttributedString alloc] initWithString: word attributes:@{NSFontAttributeName: [UIFont fontWithName:@"HelveticaNeue-Bold" size:17.0f]}];
      
    } else {
      substring = [[NSAttributedString alloc] initWithString: word attributes:@{NSFontAttributeName: [UIFont fontWithName:@"HelveticaNeue" size:17.0f]}];
    }
    [attrString appendAttributedString: substring];
    if( word != [words lastObject])
    {
      [attrString appendAttributedString: space];
    }
  }
  return attrString;
}




- (UITableViewCell *)tableView:(UITableView *) tbleView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    CallHistoryType * history = (CallHistoryType *)[historyRecords objectAtIndex:indexPath.row];
    HistoryRecordTableViewCell *cell = nil;
    NSString * identifier = kHistoryCell;
    
    if( [self.tableView respondsToSelector:@selector(dequeueReusableCellWithIdentifier:forIndexPath:)])
    {
        cell = [self.tableView dequeueReusableCellWithIdentifier:identifier forIndexPath:indexPath];
    }
    else
        cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
    
    cell.tag = [indexPath row];
    [[HistoryPresenter sharedPresenter] fillHistoryCell:cell WithData:history];
    [cell.infoRecordButton addTarget:self action:@selector(infoButtonTap:) forControlEvents:UIControlEventTouchUpInside];
    
    return cell;
}

- (void) tableView:(UITableView *)tableView_ didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView_ deselectRowAtIndexPath:indexPath animated:YES];
    HistoryRecordTableViewCell *cell = [tableView_ cellForRowAtIndexPath:indexPath];
    CallHistoryType * history = (CallHistoryType *)[historyRecords objectAtIndex:indexPath.row];
    self.lastSelectedUri = history.uri;
    
    NumberType * number = [DBManager.sharedManager numberForUri: history.uri];
    if( [number contact] ){
        [[AppDelegate shared].voip makeCall: number.uri withVideo: NO];
    }
    else
    {
        DDLogDebug(@"Popup dialog for %@", history.uri );
        DDLogDebug(@"showUnknownNumberSheet");
        choceUri = history.uri;
        ParsedUri *parsedUri = [choceUri parseUri];
        if (parsedUri) {
            NSString *uri = parsedUri.username;
            [self showUnknownNumberSheet:uri toCell:cell];
        }else{
            [self showUnknownNumberSheet:choceUri toCell:cell];
        }
    }
}

// Show & handle delete button on swipe gesture
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        //add code here for when you hit delete
        CallHistoryType * history = (CallHistoryType *)[historyRecords objectAtIndex: indexPath.row];
        [[DBManager sharedManager] removeCallHistoryEntry: history.objectID];
        [historyRecords removeObjectAtIndex:indexPath.row];
        [self.tableView reloadData];
    }
}

- (void) showUnknownNumberSheet:(NSString *)uri toCell:(HistoryRecordTableViewCell *)cell {
    __weak HistoryVC * weakSelf = self;
    UIAlertController * actionSheet = [UIAlertController
                                 alertControllerWithTitle:[NSString stringWithFormat:@"%@",NSLocalizedString(@"ChooseAction", @"ChooseAction")]
                                 message:[NSString stringWithFormat:@"%@", uri]
                                 preferredStyle:UIAlertControllerStyleActionSheet];
    
    
    UIAlertAction *makeCall = [UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@ : %@", NSLocalizedString(@"MakeCallOn", "MakeCallOn"), uri]
                                                        style:UIAlertActionStyleDefault
                                                      handler:^(UIAlertAction * _Nonnull action) {
                                                          DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",actionSheet.actions ,actionSheet.keyCommands);
                                                          [[AppDelegate shared].voip makeCall:self->choceUri withVideo:NO];
                                                          
                                                      }];
    UIImage * imageCall = [UIImage imageNamed:@"AudioCallButton"];
    [makeCall setValue:imageCall forKey:@"image"];
    [actionSheet addAction:makeCall];
    
    UIAlertAction *saveAsNew = [UIAlertAction actionWithTitle:NSLocalizedString(@"SaveAsNewContact", @"SaveAsNewContact")
                                                     style:UIAlertActionStyleDefault
                                                   handler:^(UIAlertAction * _Nonnull action) {
                                                       DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",actionSheet.actions ,actionSheet.keyCommands);
                                                       [weakSelf saveAsNewMobileContact];
                                                   }];
    UIImage * image = [UIImage imageNamed:@"AddButton"];
    [saveAsNew setValue:image forKey:@"image"];
    [actionSheet addAction:saveAsNew];
    
    UIAlertAction *addNumber = [UIAlertAction actionWithTitle:NSLocalizedString(@"Add to exising", @"Add to exising")
                                                        style:UIAlertActionStyleDefault
                                                      handler:^(UIAlertAction * _Nonnull action) {
                                                          DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",actionSheet.actions ,actionSheet.keyCommands);
                                                          [weakSelf showContactPickerVC];
                                                      }];
    [addNumber setValue:image forKey:@"image"];
    [actionSheet addAction:addNumber];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:NSLocalizedString(@"Cancel", @"Cancel")
                                                     style:UIAlertActionStyleCancel
                                                   handler:^(UIAlertAction * _Nonnull action) {
                                                       DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",actionSheet.actions ,actionSheet.keyCommands);
                                                       
                                                   }];
    [actionSheet addAction:cancel];
    
    /* Color tint */
    if (@available(iOS 12.0, *)) {
        if (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            [actionSheet.view setTintColor:[UIColor whiteColor]];
        }else{
            [actionSheet.view setTintColor:StyleApp.navigationColor];
        }
    } else {
        [actionSheet.view setTintColor:StyleApp.navigationColor];
    }
     
    if (is_iPad) {
        UIImageView *ivf = cell.calltypeRecordImageView;
        
        // Get the popover presentation controller and configure it.
        UIPopoverPresentationController *presentationController = [actionSheet popoverPresentationController];
        presentationController.permittedArrowDirections =
        UIPopoverArrowDirectionRight | UIPopoverArrowDirectionLeft ;
        presentationController.sourceView = cell.contentView;
        presentationController.sourceRect = ivf.frame;
        
        // Present the view controller using the popover style.
        // alert.modalPresentationStyle = UIModalPresentationPopover;
        [self presentViewController:actionSheet animated:YES completion: nil];
    }else{
        [self presentViewController:actionSheet animated:YES completion:nil];
    }
   // [self presentViewController:actionSheet animated:YES completion:nil];

}

- (NSString *) numberForUnknownNumberView
{
  NSString * uri = [self.lastSelectedUri phone];
  if( !uri ) uri = self.lastSelectedUri;
  return uri;
}

- (void)controllerWillChangeContent:(NSFetchedResultsController *)controller
{
  [self.tableView beginUpdates];
}

- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller
{
  [self.tableView endUpdates];
}

- (void)controller:(NSFetchedResultsController *)controller didChangeObject:(id)anObject atIndexPath:(NSIndexPath *)indexPath forChangeType:(NSFetchedResultsChangeType)type newIndexPath:(NSIndexPath *)newIndexPath
{
  switch ( type ) {
    case NSFetchedResultsChangeUpdate:
      [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
      break;
    case NSFetchedResultsChangeInsert:
      [self.tableView insertRowsAtIndexPaths:@[newIndexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
      break;      
    break;
    case NSFetchedResultsChangeDelete:
      [self.tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation: UITableViewRowAnimationAutomatic];
      break;
    break;
    default:
      break;
  }
}



// In a story board-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    
    if( [[segue identifier] isEqualToString: kContactDetailsSegueStoryboardID])
    {
        ContactDetailsViewController * vc = [segue destinationViewController];
        if (vc) {
            vc.objectID = sender;
        }
    }
    else if( [[segue identifier] isEqualToString: kContactCreateSegueStoryboardID])
    {
        // NewContactViewController * vc = [segue destinationViewController];
        //set contact details
        // (void) vc;
    }
    
}

- (void) showWarningAccess{
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"Warning", @"Warning")
                                                                   message:NSLocalizedString(@"ContactsInfo", @"ContactsInfo")
                                                            preferredStyle:UIAlertControllerStyleAlert];
    
        UIAlertAction* defaultAction = [UIAlertAction actionWithTitle:NSLocalizedString(@"GoToSettings", @"GoToSettings") style:UIAlertActionStyleDefault
                                                              handler:^(UIAlertAction * action) {
                                                                  DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",alert.actions ,alert.keyCommands);
                                                                  [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];

                                                              }];
        
        [alert addAction:defaultAction];
    
    UIAlertAction *cancel = [UIAlertAction actionWithTitle:@"OK"
                                                     style:UIAlertActionStyleCancel
                                                   handler:^(UIAlertAction * _Nonnull action) {
                                                       DDLogDebug(@"\n\n alert actions show :%@ \n keyCommands : %@ \n\n",alert.actions ,alert.keyCommands);
                                                       
                                                   }];
    [alert addAction:cancel];
    if ([AppDelegate shared].window.rootViewController.presentedViewController){
        [[AppDelegate shared].window.rootViewController.presentedViewController
         dismissViewControllerAnimated:YES completion:nil];
        sleep(1);
    }
    [self presentViewController:alert animated:YES completion:nil];
    
}

#pragma mark CNContact create new
static BOOL isCreate = NO;
- (void) saveAsNewMobileContact {
    isCreate = YES;
    DDLogDebug(@"choceUri -> %@",choceUri);
    CNMutableContact *mutableContact = [[CNMutableContact alloc] init];
/**/
 
 NSMutableArray *phones = [NSMutableArray new];
 NSMutableArray *sips = [NSMutableArray new];
    NSString *schema = [self parsedSchema:choceUri] ;
    
    if (schema) {
        if ([schema isEqualToString:kSchemeTel]) {
            DDLogDebug(@"Choce uri -> %@",choceUri);
            if (choceUri.length) {
                CNPhoneNumber * phone =[CNPhoneNumber phoneNumberWithStringValue:[Tools.shared scannerTel:choceUri]];
                [phones addObject:[CNLabeledValue labeledValueWithLabel:CNLabelPhoneNumberMobile value:phone]];
            }
        }else{
            DDLogDebug(@"Choce uri -> %@",choceUri);
            if (choceUri.length) {
                CNLabeledValue *labeledValue = [[CNLabeledValue alloc] initWithLabel:@"SIP URI" value:choceUri];
                [sips addObject:labeledValue];
            }
        }
        
        if ([phones count]) mutableContact.phoneNumbers = phones;
        if ([sips count]) mutableContact.urlAddresses = sips;
        
        /* Show Contact View Controller*/
        CNContactViewController *contactVC = [CNContactViewController viewControllerForNewContact:mutableContact];
        contactVC.delegate = self;
        contactVC.allowsEditing = YES;
        contactVC.allowsActions = YES;
        
        [contactVC setEditing:YES];
        // Display the view
        UIView *navigationView = [self.navigationController view];
        UINavigationBar *bar = [self.navigationController navigationBar];
        
        self.tabBarController.tabBar.hidden = YES;

        navigationView.backgroundColor = bar.backgroundColor;
        [self.navigationController showViewController:contactVC sender:self];
    }
}

- (void) showContactPickerVC {
    CNContactPickerViewController *contactPicker = [CNContactPickerViewController new];
    contactPicker.delegate = self;
    [self.navigationController presentViewController:contactPicker animated:YES completion:nil];
}

- (void) contactPicker:(CNContactPickerViewController *)picker didSelectContact:(CNContact *)contact {
    [self contactDetails:contact];
}

- (void)contactViewController:(CNContactViewController *)viewController didCompleteWithContact:(CNContact *)contact{
    DDLogDebug(@"\n\n  %@ \n vc -> %@  \n contact -> %@ \n\n ", NSStringFromSelector(_cmd), viewController, contact);
   if (isCreate) {
        if (contact)[[DBManager sharedManager] parseContactWithContact:contact inObjectID:nil];
    }
    //    }else{
//        if (contact)[[DataBase share] parseContactWithContact:contact inObjectID:objectID];
//    }
    
    [self.navigationController popViewControllerAnimated:NO];
    self.tabBarController.tabBar.hidden = NO;
}

-(void) contactDetails:(CNContact *)contact {
    
    if (!contact) {
        DDLogDebug(@"\n\n No contact");
        return;
    }
    
    self.tabBarController.tabBar.hidden = YES;
    
    DDLogDebug(@"NAME identifier :: %@", contact.identifier);
    DDLogDebug(@"FAMILY NAME :: %@", contact.familyName);
    DDLogDebug(@"GIVEN NAME :: %@",  contact.givenName);
    DDLogDebug(@"MIDDLE NAME :: %@", contact.middleName);
    
    NSMutableDictionary *dict = [NSMutableDictionary new];
    NSMutableArray *phones = [NSMutableArray new];
    NSMutableArray *sips = [NSMutableArray new];
    
    NSArray * contactPhones = [[contact.phoneNumbers valueForKey:@"value"] valueForKey:@"digits"];
    DDLogDebug(@"Contact phones -> %@", contactPhones);
    int i = 0;
    for (NSString *currentPhone in contactPhones) {
        /* lebel */
        CNLabeledValue *phoneLabeledValue = [contact.phoneNumbers objectAtIndex:i];
        NSString *label = phoneLabeledValue.label;
        label = [CNLabeledValue localizedStringForLabel:label];
        CNPhoneNumber * phone =[CNPhoneNumber phoneNumberWithStringValue:currentPhone];
        [phones addObject:[CNLabeledValue labeledValueWithLabel:label value:phone]];
        i++;
    }
    
    NSArray *urlAddresses = contact.urlAddresses;
    for (CNLabeledValue *labeledValue in urlAddresses) {
        DDLogDebug(@"url -> %@", labeledValue);
        NSString *url = [labeledValue valueForKey:@"value"];
        NSArray *sipArray = [url componentsSeparatedByString:@"@"];
        if (sipArray.count == 2) {
            [sips addObject:labeledValue];
        }
    }
    
    
    NSString *schema = [self parsedSchema:choceUri] ;
    
    if (![schema isEqualToString:kSchemeSip]) {
        DDLogDebug(@"Choce uri -> %@",choceUri);
        if (choceUri.length) {
            choceUri = [Tools.shared scannerTel:choceUri];
            CNPhoneNumber * phone =[CNPhoneNumber phoneNumberWithStringValue:choceUri];
            [phones addObject:[CNLabeledValue labeledValueWithLabel:CNLabelPhoneNumberMobile value:phone]];
        }
    }else{
        DDLogDebug(@"Choce uri -> %@",choceUri);
        if (choceUri.length) {
            CNLabeledValue *labeledValue = [[CNLabeledValue alloc] initWithLabel:@"SIP URI" value:choceUri];
            [sips addObject:labeledValue];
        }
    }
    
    
    
    dict[@"givenName"] = contact.givenName;
    dict[@"familyName"] = contact.familyName;
    dict[@"organizationName"] = contact.organizationName;
    dict[kSchemeTel] = [NSArray arrayWithArray:phones];
    dict[kSchemeSip] = [NSArray arrayWithArray:sips];
    
    CNMutableContact *curContact = contact.mutableCopy;
    
    if ([self updateContact:curContact contactData:dict]) {
        if (curContact)
            [[DBManager sharedManager] parseContactWithContact:curContact];
    }
}

- (NSString *) parsedUriFoType:(NSString *)uri{
    ParsedUri * parsed = [uri parseUri];
    if (parsed) {
        return [self parsedSchema:parsed.username];
    }else{
        return nil;
    }
}

#define regular @"[a-z A-Z]"
#define LIMIT_NUM 5
- (NSString *) parsedSchema:(NSString *)phone {
    NSString *scanerPhone = [Tools.shared scannerPhone:phone];

    if ([scanerPhone length] > LIMIT_NUM) {
        phone = scanerPhone;
    }
    
    DDLogDebug(@"\n\r is parsed ->  %@ \n\r", phone);

    NSError *error = nil;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regular
                                                                           options:NSRegularExpressionAllowCommentsAndWhitespace
                                                                             error:&error];
    
    NSString *result = [regex stringByReplacingMatchesInString:phone
                                                       options:0
                                                         range:NSMakeRange(0, [phone length])
                                                  withTemplate:@""];
    
   DDLogDebug(@"\n\r is parsed Regular result  %@ \n\r", result);
    
    if (phone.length == result.length) {
        if (phone.length > LIMIT_NUM){
            return kSchemeTel;
        }else{
            return kSchemaExt;
        }
    }else{
        return  kSchemeSip;
    }
}

- (BOOL) updateContact:(CNMutableContact *)contact contactData:(NSDictionary *)dict {
    
    contact.givenName = [dict objectForKey:@"givenName"];
    contact.familyName = [dict objectForKey:@"familyName"];
    contact.organizationName = [dict objectForKey:@"organizationName"];
    
    contact.phoneNumbers = dict[kSchemeTel];
    contact.urlAddresses = dict[kSchemeSip];
    
    if ([dict objectForKey:@"imageData"]) {
        contact.imageData = [dict objectForKey:@"imageData"];
    }
    
    CNContactStore *store = [[CNContactStore alloc] init];
    CNSaveRequest *saveRequest = [[CNSaveRequest alloc] init];
    [saveRequest updateContact:contact];
    
    self.tabBarController.tabBar.hidden = NO;
    
    NSError *error;
    if([store executeSaveRequest:saveRequest error:&error]) {
        DDLogDebug(@"Save contact store");
        [Tools.shared showAlert:@"Save contact store" inViewController:self];
        return YES;
    }else {
        DDLogDebug(@"save error : %@", [error description]);
        [Tools.shared showAlert:[error localizedDescription] inViewController:self];
        return NO;
    }
    
}
@end
