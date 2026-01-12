//
//  ContactDetailsViewController.m
//  softphone
//
//  Created by Anton Shavarin on 19/10/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "ContactDetailsViewController.h"

@interface ContactDetailsViewController () {
    SettingsPresenter* settingsPresenter;
}

@end

@implementation ContactDetailsViewController

NSString* kCardProfileCell = @"CardProfile";
NSString* kPresenceStatusKeyPathCell = @"presenceStatus";
BOOL willCreateNewCNContact = NO;
BOOL areGroupsCollapsed = YES;
BOOL isCreated = NO;
BOOL isMobileContact = NO;
bool isDomainType = NO;
NSString* choceUri = @"";

NSMutableArray <NumberType*>* sortedTels;

@synthesize objectID;
@synthesize vcard;

#pragma mark - initialisation
- (void)viewDidLoad {
    [super viewDidLoad];
    // ObjectID is passed via segue
    // Do any additional setup after loading the view.
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.mainTableView];
    self.mainTableView.delegate = self;
    self.mainTableView.dataSource = self;
    settingsPresenter = [[SettingsPresenter alloc] init];
    self.title = NSLocalizedString(@"Contact details", @"Contact details");
    [self.mainTableView setSeparatorColor:StyleApp.navigationColor];
    
    // prevent weird UI appearence
    areGroupsCollapsed = YES;
    
    [self.mainTableView registerNib:[UINib nibWithNibName:@"CardProfileTableViewCell" bundle:nil] forCellReuseIdentifier:kCardProfileCell];
    [self.mainTableView registerNib:[UINib nibWithNibName:@"HistoryRecordTableViewCell" bundle:nil] forCellReuseIdentifier:@"history"];
     [self.mainTableView registerNib:[UINib nibWithNibName:@"GroupsTableViewCell" bundle:nil] forCellReuseIdentifier:@"GroupsCell"];
    [self.mainTableView registerNib:[UINib nibWithNibName:@"PhoneNumberTableViewCell" bundle:nil] forCellReuseIdentifier:@"PhoneNumberCell"];
    [self.mainTableView registerNib:[UINib nibWithNibName:@"SwitcherTableViewCell" bundle:nil] forCellReuseIdentifier:@"action"];
    [self.mainTableView registerNib:[UINib nibWithNibName:@"AddContactTableViewCell" bundle:nil] forCellReuseIdentifier:@"add"];
    
    vcard = [DBManager.sharedManager.moc objectWithID:objectID];
    
    sortedTels = [[ContactAdapter sharedAdapter] getSortedTelephoneNumbers:vcard];
    
    isMobileContact = ([vcard.categories isEqualToString:kMobileContactType])? YES:NO;
    isDomainType = ([[vcard categories] isEqualToString:kDomainContactType])? YES:NO;
    self.historyFRC = [[FetchedResultsManager sharedManager] fetchedHistoryControllerForIndividual: self.objectID];
    if (self.historyFRC != nil) {
        self.historyFRC.delegate = self;
        NSError * error = nil;
        [self.historyFRC performFetch:&error];
        
        if (!error) {
            self.latestCalls = [self getCallsCollection];
        }
        else {
            DDLogDebug(@"Exception in contact details fetch with description: %@", error.localizedDescription);
        }
    }
    
    [self presetStyle];
    
    [[NSNotificationCenter defaultCenter] addObserver: self selector:@selector(onPresenceStatusChanged:) name: kNotificationPresenceStatusChanged object:nil];
    [[NSNotificationCenter defaultCenter] addObserver: self selector:@selector(refresh) name: UIApplicationWillEnterForegroundNotification object: nil];
    
    [self addObserver:self forKeyPath: kPresenceStatusKeyPathCell options: NSKeyValueObservingOptionNew context:(__bridge void *)self];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refresh)
                                                 name:kContactsDidChangeNotification
                                               object:nil];
}


- (void)dealloc
{
    //[self removeObserver: self forKeyPath: kCollapsedLastCallsKeyPath];
    [self removeObserver: self forKeyPath: kPresenceStatusKeyPathCell];
    [[NSNotificationCenter defaultCenter] removeObserver: self];
}

#pragma mark - appearence
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear: animated];
    self.tabBarController.tabBar.hidden = NO;
    [self refresh];
}

- (void) viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
}

- (void) viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear: animated];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.mainTableView setBackgroundColor:StyleApp.navigationColor];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {

    
    if (section == 2) {
        return NSLocalizedString(@"TelNumbers", @"TelNumbers");
    }
    else if (section == 3) {
        return NSLocalizedString(@"Actions", @"Actions");
    }
    else if (section == 4) {
        if (self.latestCalls != nil && self.latestCalls.count > 0) {
            return NSLocalizedString(@"Last calls", @"Last calls");
        }
        else {
            return @"";
        }
    }
    else {
        return @"";
    }
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    ////////////////////////////////////////////////////////////
    // Set cell edges MUST be called here and not in
    // cellForRowAtIndexpath or it won't work on some devices
    ////////////////////////////////////////////////////////////
    [settingsPresenter setCellEdges:cell forTableView:tableView andIndexPath:indexPath];
}

#pragma mark - TableView
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        return [self heightForGroupsCell];
    }
    else if (indexPath.section == 1) {
        return 78; // this is the card profile default
    }
    return defaultTableRowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section > 1) {
        return defaultTableRowHeight;
    }
    else {
        // empty header
        return 10.0;
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    //////////////////////////////////////////////////////////////
    // Sections are: groups, contact, numbers, actions, calls  //
    ////////////////////////////////////////////////////////////
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        // groups
        case 0:
            return 1;
        // contact
        case 1:
            return 1;
        // numbers
        case 2:
            return sortedTels.count;
        // actions. 3 for mobile, 4 for rest
        case 3:
            if (isMobileContact) {
                return 1;
            }
            else {
                if (isDomainType) {
                    return 4;
                }
                else {
                    return 3;
                }
            }
        // recent calls. from 0 til 3
        case 4:
            if (self.latestCalls != nil && self.latestCalls.count > 0) {
                if (self.latestCalls.count > 2) {
                    return 2;
                }
                else {
                    return self.latestCalls.count;
                }
            }
            else {
                return 0;
            }
        default:
            return 0;
    }
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [[ContactsPresenter sharedPresenter] setHeaderBackgroundColor:view];
    UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
    [header.textLabel setTextColor:[UIColor whiteColor]];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        // groups
        GroupsTableViewCell *cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"GroupsCell"];
        
        if (areGroupsCollapsed) {
            if (vcard.groups.count > 1) {
                [cell.disclosureButton setHidden:NO];
            }
            else {
                [cell.disclosureButton setHidden:YES];
            }
            
            // first one
            if (vcard.groups != nil && vcard.groups.count > 0) {
                GroupType* firstGroup = vcard.groups.allObjects[0];
                cell.titleLabel.text = [NSString stringWithFormat:@"%@", firstGroup.fullName];
            }
            
            return cell;
        }
        else {
            [cell.disclosureButton setHidden:YES];
            
            NSArray* groups = vcard.groups.allObjects;
            
            cell.titleLabel.text = @"";
            for (GroupType* group in groups) {
                cell.titleLabel.text = [NSString stringWithFormat:@"%@ \n %@", cell.titleLabel.text, group.fullName];
            }
            
            return cell;
        }
    }
    // contact
    else if (indexPath.section == 1) {
        CardProfileTableViewCell *profileCell = [self.mainTableView dequeueReusableCellWithIdentifier:@"CardProfile" forIndexPath:indexPath];
        
        profileCell.fullnameLabel.text = vcard.fullName;
        NSString* status = @"";
        if (vcard.presence != 0) {
            status = [[AppDelegate shared].impp presenceStatusForUri:vcard.imppUri];
//            if ([status isEqualToString:kPresenceStatusUnknown] ||
//                [status isEqualToString:kPresenceStatusOffline]) {
//                status = @"Не в сети";
//            }else if ([status isEqualToString:kPresenceStatusOnline]){
//                status = @"В сети";
//            }
           profileCell.statusLabel.text = @"";
        }
        
        if( status == nil ||
           NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusUnknown ] ||
           NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusOffline ]
           )
        {
            UIImage *image = [UIImage imageWithData:vcard.imageData];
            if (image) {
                UIImageView *addImageView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, 55, 55)];
                CGRect rect = CGRectMake(0,0,55,55);
                UIGraphicsBeginImageContext( rect.size );
                [image drawInRect:rect];
                UIImage *picture1 = UIGraphicsGetImageFromCurrentImageContext();
                UIGraphicsEndImageContext();
                NSData *imageData = UIImagePNGRepresentation(picture1);
                UIImage *img =[UIImage imageWithData:imageData];
                [addImageView  setImage:image];
                [addImageView  setContentMode:UIViewContentModeScaleAspectFill];
                addImageView.layer.cornerRadius = img.size.width/2;
                addImageView.clipsToBounds = YES;
                
                [profileCell.profileImageView setImage:[UIImage new]];
                [profileCell.profileImageView addSubview:addImageView];
                
                if (isMobileContact) {
                    // mobile contacts don't have status, set company name instead
                    if (vcard.organization != nil) {
                        if (![vcard.organization isEqualToString:@""]) {
                            profileCell.statusLabel.text = [NSString stringWithFormat:@"%@: %@", NSLocalizedString(@"Company", @"Company"), vcard.organization];
                        }
                    }
                }
            }
            else{
                profileCell.profileImageView.image = [UIImage imageNamed:@"ContactGrey"];
            }
            [[ContactsPresenter sharedPresenter] setCardProfileCellStyle: profileCell];
            if (!isMobileContact && [status isEqualToString:kPresenceStatusOffline]){
                status = @"Не в сети";
                profileCell.statusLabel.text = status;
            }else{
                profileCell.statusLabel.text = @"";
            }
        }
        else if( [status isEqualToString: kPresenceStatusBusy ] )
        {
            profileCell.profileImageView.image = [UIImage imageNamed:@"ContactRed"];
        }
        else if( [status isEqualToString: kPresenceStatusTalking ] || [status isEqualToString: kPresenceStatusAlerting ] )
        {
            profileCell.profileImageView.image = [UIImage imageNamed:@"ContactYellow"];
        }
        else
        {
            profileCell.profileImageView.image = [UIImage imageNamed:@"ContactGreen"];
            if (!isMobileContact && [status isEqualToString:kPresenceStatusOnline]){
                status = @"В сети";
                profileCell.statusLabel.text = status;
            }else{
                profileCell.statusLabel.text = @"";
            }

        }
        
        if ([profileCell respondsToSelector:@selector(setSeparatorInset:)]) {
            [profileCell setSeparatorInset:UIEdgeInsetsZero];
        }
        
        [[ContactsPresenter sharedPresenter] setDetailsCell:profileCell];
        return profileCell;
    }
    // numbers
    else if (indexPath.section == 2) {
        PhoneNumberTableViewCell *cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"PhoneNumberCell"];
        [[ContactsPresenter sharedPresenter] setDetailsCell:cell];
        
        // get phone from vcard
        NSArray* phones = sortedTels;
        NumberType* phone = (NumberType*) phones[indexPath.row];
        
        if (phone != nil) {
            if ([phone.type isEqualToString:kPhoneTypeSip]) {
                [cell.videoCallButton setHidden:YES];
                [cell.separatorView setHidden:YES];
                // [cell.videoCallButton addTarget:self action:@selector(onVideoCall:) forControlEvents:UIControlEventTouchUpInside];
            }
            else {
                
            }
            
            NSString* tel;
            if (![phone.type isEqualToString:kPhoneTypeSip]) {
                if (!isMobileContact) {
                   
                    tel = [Tools.shared scannerTel:phone.uri];
                }
                else {
                    tel = phone.uri;
                }
            }
            else {
                tel = phone.uri;
                if (isNeedVideo) {
                    cell.videoCallButton.hidden = NO;
                    cell.separatorView.hidden = NO;
                    [cell.videoCallButton addTarget:self action:@selector(onVideoCall:) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    cell.videoCallButton.hidden = YES;
                    cell.separatorView.hidden = YES;
                }
            }
           
            cell.linkedUri = tel;
            cell.titleNumberLabel.text = NSLocalizedString(phone.type, @"Existing localized string");
            cell.detailNumberLabel.text = tel;
            
            if (!isMobileContact) {
                [[BasicPresenter sharedPresenter] removePrefixes:cell.detailNumberLabel];
            }
            
            [cell.audioCallButton addTarget:self action:@selector(onAudioCall:) forControlEvents:UIControlEventTouchUpInside];
        }

        return cell;
    }
    // actions
    else if (indexPath.section == 3) {
        // 1 static cells are for mobile
        // 4 static cells are for rest
        // observe status
        if (indexPath.row == 0 && !isMobileContact && isDomainType) {
            SwitcherTableViewCell* cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"action"];
            
            [settingsPresenter presetSwitcherCell:cell];
            cell.labelTitle.text = NSLocalizedString(@"Presence information", @"Observe status");
            [cell.switcher setOn:[vcard.presence boolValue]];
            [cell.switcher addTarget:self action:@selector(onPresenceChange:) forControlEvents:UIControlEventValueChanged];
            
            return cell;
        }
        // favourite contact
        else if ((indexPath.row == 1 && !isMobileContact && isDomainType) || (indexPath.row == 0 && (isMobileContact || !isDomainType))) {
            SwitcherTableViewCell* cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"action"];
            
            [settingsPresenter presetSwitcherCell:cell];
            cell.labelTitle.text = NSLocalizedString(@"Favourite contact", @"Favourite contact");
            [cell.favouritesImageView setHighlighted:NO];
            [cell.switcher setOn:[vcard.favorite boolValue]];
            [cell.switcher addTarget:self action:@selector(onFavouriteChange:) forControlEvents:UIControlEventValueChanged];
            
            return cell;
        }
        else if ((indexPath.row == 2 && !isMobileContact && isDomainType) || (indexPath.row == 1 && (isMobileContact || !isDomainType))) {
            AddContactTableViewCell* cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"add"];
            [[ContactsPresenter sharedPresenter] setDetailsCell:cell];
            [cell.labelTitle setFont:[UIFont boldSystemFontOfSize:17]];
            
            cell.labelTitle.text = NSLocalizedString(@"Save as new", @"Save as new");
            
            return cell;
        }
        else {
            AddContactTableViewCell* cell = [self.mainTableView dequeueReusableCellWithIdentifier:@"add"];
            [[ContactsPresenter sharedPresenter] setDetailsCell:cell];
            [cell.labelTitle setFont:[UIFont boldSystemFontOfSize:17]];
            
            cell.labelTitle.text = NSLocalizedString(@"Add to exising", @"Add to exising");
            
            return cell;
        }
    }
    // history
    else {
        HistoryRecordTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"history"];

        NSDictionary* dic = self.latestCalls[indexPath.row];
        CallHistoryType * item = dic[@"Value"];
        
        if (cell) {
            [[HistoryPresenter sharedPresenter] fillHistoryCell:cell WithData:item];
            [cell.infoRecordButton setHidden:YES]; // useless at this screen
            
            // move this to presenter later
            cell.preservesSuperviewLayoutMargins = false;
            cell.separatorInset = UIEdgeInsetsZero;
            cell.layoutMargins = UIEdgeInsetsZero;
        }
        
        return cell;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell * cell = [self.mainTableView cellForRowAtIndexPath:indexPath];
    
    [self.mainTableView deselectRowAtIndexPath:indexPath animated:NO];
    
    if (indexPath.section == 0) {
        [self onGroupsClick:cell];
    }
    // actions
    else if(indexPath.section == 3) {
        // show status & favourite are controlled by switchers
        // save as new
        if((indexPath.row == 2 && !isMobileContact && isDomainType) || (indexPath.row == 1 && (isMobileContact || !isDomainType)))
        {
            [self saveAsNewMobileContact:cell];
        }
        // add to existing
        else if ((indexPath.row == 3 && !isMobileContact && isDomainType) || (indexPath.row == 2 && (isMobileContact || !isDomainType))) {
            [self addToExistingMobileContact:cell];
        }
    }
    // last calls
    else if (indexPath.section == 4) {
        if (self.latestCalls.count > indexPath.row) {
            NSDictionary * dict = self.latestCalls[indexPath.row];
            CallHistoryType * item = dict[@"Value"];
            
            if (item) {
                [[AppDelegate shared].voip makeCall: item.uri withVideo: NO];
            }
        }
    }
}

- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.mainTableView reloadData];
    });
}

- (void)contactViewController:(CNContactViewController *)viewController didCompleteWithContact:(CNContact *)contact{
    DDLogDebug(@"\n\n  %@ \n vc -> %@  \n contact -> %@ \n\n ", NSStringFromSelector(_cmd), viewController, contact);
    if (isCreated) {
        if (contact)[DBManager.sharedManager parseContactWithContact:contact inObjectID:nil];
        [self dismissViewControllerAnimated:YES completion:nil];
        
    }else{
        if (contact)[DBManager.sharedManager parseContactWithContact:contact inObjectID:objectID];
        [self.navigationController popViewControllerAnimated:NO];
    }
    
    self.tabBarController.tabBar.hidden = NO;
    
}

#pragma mark - Notifications
- (void) onPresenceStatusChanged : (NSNotification *) notification
{
    NSDictionary * dict = [notification object];
    NSString * uri = dict[ kImppDictionaryUri];
    if( [vcard.imppUri isEqualToString: uri])
    {
        [[self mainTableView] reloadData];
    }
}

- (void) refresh {
    [self updateDisplayData];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.mainTableView reloadData];
    });
}

- (void) onModify: (id) sender {
    willCreateNewCNContact = NO;
    vcard = (IndividualType *)[DBManager.sharedManager objectWithID: self.objectID];
    if( vcard.identifier ) {
        CNContactStore *store = [[CNContactStore alloc] init];
        id keysToFetch = @[[CNContactViewController descriptorForRequiredKeys]];
        CNContact *contact = [store unifiedContactWithIdentifier:vcard.identifier keysToFetch:keysToFetch error:nil];
        CNContactViewController *contactVC = [CNContactViewController viewControllerForContact:contact];
        contactVC.delegate = self;
        contactVC.allowsEditing = YES;
        contactVC.allowsActions = YES;
        
        [contactVC setEditing:YES];
        // Display the view
        UIView *navigationView = [self.navigationController view];
        UINavigationBar *bar = [self.navigationController navigationBar];
        
        navigationView.backgroundColor = bar.backgroundColor;
        
        self.tabBarController.tabBar.hidden = YES;
        [self.navigationController showViewController:contactVC sender:self];
    }
}

#pragma mark - Private
- (void) updateDisplayData
{
    vcard = (IndividualType *)[DBManager.sharedManager objectWithID: self.objectID];
    if( !vcard)
    {
        DDLogDebug(@"The displayed object was deleted");
        [self.navigationController popToRootViewControllerAnimated:YES];
        return;
    }
    
    NSAssert( [vcard isKindOfClass:[IndividualType class]], @"Must have individual here");

    if([vcard.categories rangeOfString: kMobileContactType].location == NSNotFound )
    {
        self.navigationItem.rightBarButtonItem = nil;
    }
    else
    {
        self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem: UIBarButtonSystemItemEdit target: self action:@selector(onModify:)];
    }
}

- (CGFloat) heightForGroupsCell
{
    if (vcard.groups != nil && vcard.groups.count > 0) {
        if(areGroupsCollapsed)
        {
            return 28.0f;
        }
        else {
            return (9 * vcard.groups.count) + 17;
        }
    }
    else {
        return 0;
    }
}

- (void) saveAsNewMobileContact:(UITableViewCell *)cell  {
    isCreated = YES;
    NSMutableArray *phones = [NSMutableArray new];
    NSMutableArray *sips = [NSMutableArray new];
    
    CNMutableContact *mutableContact = [[CNMutableContact alloc] init];
    NSArray *array = [vcard.fullName componentsSeparatedByString:@" "];
    if ([array count] == 2) {
        mutableContact.givenName = [array firstObject];
        mutableContact.familyName = [array lastObject];
    }else{
        mutableContact.givenName = vcard.fullName;
    }
    
    for (NSDictionary *dic in vcard.phones.allObjects) {
        DDLogDebug(@"number dic -> %@", dic);
        NSString *number = [Tools.shared scannerTel:dic[@"uri"]];
        CNPhoneNumber * phoneNumber =[CNPhoneNumber phoneNumberWithStringValue:number];
        [phones addObject:[CNLabeledValue labeledValueWithLabel:CNLabelPhoneNumberMobile value:phoneNumber]];
    }
    
    if ([phones count])
        mutableContact.phoneNumbers = phones;
    
    for (NSDictionary *dic in vcard.sip.allObjects) {
        DDLogDebug(@"sip dic -> %@", dic);
        NSString *number = [dic objectForKey:@"number"];
        CNLabeledValue *labeledValue = [[CNLabeledValue alloc] initWithLabel:@"SIP URI" value:number];
        [sips addObject:labeledValue];
    }
    
    if ([sips count])
        mutableContact.urlAddresses = sips;
    
    CNContactViewController *contactVC = [CNContactViewController viewControllerForNewContact:mutableContact];
    contactVC.delegate = self;
    contactVC.allowsEditing = YES;
    contactVC.allowsActions = YES;
    
    [contactVC setEditing:YES];
    // Display the view
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:contactVC];
    
    [self presentViewController:navigationController animated:YES completion:nil];
}

- (void) addToExistingMobileContact:(UITableViewCell *)cell  {
    isCreated = NO;
    [self showNumberActionSheet:cell];
}

- (void) showNumberActionSheet:(UITableViewCell *)cell {
    
    NSMutableArray *array = [NSMutableArray new];
    
    UIAlertController *alertController = [UIAlertController
                                          alertControllerWithTitle:NSLocalizedString(@"Select number", @"Select number")
                                          message:@""
                                          preferredStyle:UIAlertControllerStyleActionSheet];
    
    for (NSDictionary *dic in vcard.phones.allObjects) {
        DDLogDebug(@"dic -> %@", dic);
        NSString *currentPhone = [Tools.shared scannerTel:[dic objectForKey:@"number"]];
        [array addObject:[Tools.shared phoneFormat:currentPhone brackets:YES]];
        UIAlertAction *actionPhone = [UIAlertAction
                                      actionWithTitle:[Tools.shared phoneFormat:currentPhone brackets:YES]
                                      style:UIAlertActionStyleDefault
                                      handler:^(UIAlertAction *action){
                                          DDLogDebug(@"ActionPhone action -> %@", action);
                                          [self choceNumber:action inArray:array];
                                      }];
        [alertController addAction:actionPhone];
    }
    
    for (NSDictionary *dic in vcard.sip.allObjects) {
        DDLogDebug(@"dic -> %@", dic);
        NSString *uri = [dic objectForKey:@"number"];
        [array addObject:uri];
        UIAlertAction *actionSip = [UIAlertAction
                                    actionWithTitle:uri
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction *action){
                                        DDLogDebug(@"ActionPhone action -> %@", action);
                                        [self choceNumber:action inArray:array];
                                    }];
        [alertController addAction:actionSip];
    }
    
    UIAlertAction *cancelAction = [UIAlertAction
                                   actionWithTitle:NSLocalizedString(@"Cancel", @"Cancel")
                                   style:UIAlertActionStyleCancel
                                   handler:^(UIAlertAction *action){
                                       DDLogDebug(@"Cancel action");
                                       [self choceNumber:action inArray:array];
                                       self.tabBarController.tabBar.hidden = NO;
                                       
                                   }];
    [alertController addAction:cancelAction];
    
    self.tabBarController.tabBar.hidden = YES;
    
    if (is_iPad) {
        UIImageView *ivf = [cell viewWithTag:22];
        
        // Get the popover presentation controller and configure it.
        UIPopoverPresentationController *presentationController = [alertController popoverPresentationController];
        presentationController.permittedArrowDirections =
        UIPopoverArrowDirectionRight | UIPopoverArrowDirectionLeft ;
        presentationController.sourceView = cell.contentView;
        presentationController.sourceRect = ivf.frame;
        
        // Present the view controller using the popover style.
        // alert.modalPresentationStyle = UIModalPresentationPopover;
        [self presentViewController:alertController animated:YES completion: nil];
    }else{
        [self presentViewController:alertController animated:YES completion:nil];
    }
}

- (void) choceNumber:(UIAlertAction *)action inArray:(NSArray *)array{
    DDLogDebug(@"\n\n action -> %@ \n array -> %@ \n ", action, array);
    
    NSString *choce = action.title;
    for (NSString *uri in array) {
        if ([uri isEqualToString:choce]) {
            DDLogDebug(@"choce -> %@", uri);
            choceUri = uri;
            [self showContactPickerVC];
        }
    }
}

- (void) showContactPickerVC {
    CNContactPickerViewController *contactPicker = [CNContactPickerViewController new];
    contactPicker.delegate = self;
    [self presentViewController:contactPicker animated:YES completion:nil];
}

// CNContactPickerViewController delegate method
- (void) contactPicker:(CNContactPickerViewController *)picker didSelectContact:(CNContact *)contact {
    [self getContactDetails:contact];
}

-(void) getContactDetails:(CNContact *)contact {
    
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
    
    if (![choceUri hasPrefix:@"sip:"]) {
        DDLogDebug(@"Choce uri -> %@",choceUri);
        if (choceUri.length) {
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
        // [Tools.shared showAlert:@"Контакт сохранен"inViewController:self];
        if (curContact)
            [DBManager.sharedManager parseContactWithContact:curContact];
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
    
    NSError *error;
    if([store executeSaveRequest:saveRequest error:&error]) {
        DDLogDebug(@"Save contact store");
        [Tools.shared showAlert:@"Save contact store" inViewController:self];
        self.tabBarController.tabBar.hidden = NO;
        
        return YES;
    }else {
        DDLogDebug(@"save error : %@", [error description]);
        [Tools.shared showAlert:[error localizedDescription] inViewController:self];
        
        self.tabBarController.tabBar.hidden = NO;
        
        return NO;
    }
}

- (NSMutableArray*) getCallsCollection {
    NSMutableArray* resultArray = [[NSMutableArray alloc] init];
    NSUInteger rows = MIN( [self.historyFRC.fetchedObjects count], 2 );
    for( int i = 0 ; i < rows; i++)
    {
        CallHistoryType * item = [self.historyFRC.fetchedObjects objectAtIndex: i];
        ParsedUri *p = [item.uri parseUri];
        if (p.displayName.length > 1) {
            NSDictionary * dict = @{
                                    @"Title": NSLocalizedString( p.displayName,  nil), //@"Number type"),
                                    @"Value": item
                                    };
            [resultArray addObject:dict];
        }
    }
    
    return resultArray;
}

#pragma mark - Event handlers
- (IBAction) onGroupsClick: (id) sender
{
    if (self.vcard.groups != nil && self.vcard.groups.count > 1) {
        areGroupsCollapsed = !areGroupsCollapsed;
        
        NSIndexPath* indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
        [self.mainTableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    }
}

- (IBAction) onAudioCall: (UIButton*) sender {
    PhoneNumberTableViewCell* cell = (PhoneNumberTableViewCell*) [[[sender superview] superview] superview];
    if (cell != nil) {
        NSString * uri = cell.linkedUri;
        if(uri && ![Sip instance].getAllCall.count) {
            [[AppDelegate shared].voip makeCall: uri withVideo: NO];
        }
    }
}

- (IBAction) onVideoCall: (UIButton*) sender
{
    PhoneNumberTableViewCell* cell = (PhoneNumberTableViewCell*) [[[sender superview] superview] superview];
    if (cell != nil) {
        NSString * uri = cell.linkedUri;
        if( uri && ![Sip instance].getAllCall.count) {
            [[AppDelegate shared].voip makeCall: uri withVideo: YES];
        }
    }
}

- (IBAction) onPresenceChange:(id)sender
{
    UISwitch * s = (UISwitch *) sender;
    
    if (vcard.imppUri) {
        DDLogDebug(@"Presence for contact: %@", s.on? @"YES":@"NO");
        BOOL isOn = s.on;
        
        @synchronized(self.objectID) {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0) , ^{
                if( self.objectID){
                    self.objectID = [DBManager.sharedManager setPresence:isOn  vcard: self.objectID];
                }
            });
        }
    }
}

- (IBAction) onFavouriteChange:(id)sender{
    UISwitch * s = (UISwitch *) sender;
    
    DDLogDebug(@"Favourite contact: %@", s.on? @"YES":@"NO");
    BOOL isOn = s.on;
    
    @synchronized(self.objectID) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0) , ^{
            if( self.objectID){
                self.objectID = [DBManager.sharedManager setFavorite: isOn vcard: self.objectID];
            }
        });
    }
}

@end
