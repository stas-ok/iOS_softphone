//
//  ContactsViewController.m
//  softphone
//
//  Created by mikhailov on 01.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//
#import <CoreText/CoreText.h>
#import "ContactsVC.h"
#import "AppDelegate.h"
#import "Parsed.h"
#import "ContactDetailsViewController.h"
#import "NSAttributedString+Highlighting.h"

NSString * const kContactsViewControllerStoryboardID = @"ContactsVC";

static NSString * const kContactCell = @"Contact";
static NSString * const kGroupContactCell = @"Group";

static NSString * const kContactDetailsSegueStoryboardID = @"ContactDetailsSegue";
static NSString * const kContactCreateSegueStoryboardID     = @"ContactCreateSegue";

static NSString * const kContactType = @"ContactType";
static NSString * const kContactData = @"ContactData";

static NSString * const kSearchingKeyPath = @"searching";

static NSString * const kTableIndiciesDictionaryAction = @"action";
static NSString * const kTableIndiciesDictionaryObject = @"object";
static NSString * const kTableIndiciesInsert = @"insert";
static NSString * const kTableIndiciesDelete = @"delete";
static NSString * const kTableIndiciesReload = @"reload";

@interface ContactsVC ()
{
    NSArray * expandedSectionsArray;
    NSInteger selectedSegmentIndex;
}
- (NSMutableIndexSet *) expandedSections;
@property (nonatomic) BOOL searching;
@property (nonatomic, weak) IBOutlet UIView * viewCategorySelector;
@property (nonatomic, weak) IBOutlet UISegmentedControl * segmentedControl;
@property (nonatomic, weak) IBOutlet UISearchBar * searchBar;
@property (nonatomic, weak) IBOutlet UITableView * tableView;
@property (weak, nonatomic) IBOutlet UIView *emptyTableView;
@property (weak, nonatomic) IBOutlet UIButton *setting;

- (IBAction) onClick: (id) sender;
- (IBAction) onSetings:(id)sender;

@property (nonatomic, strong) NSFetchedResultsController * fetchedGroupsController;
@property (nonatomic, strong) NSFetchedResultsController * fetchedFilteredContactsController;
@property (nonatomic, strong) NSFetchedResultsController * fetchedMobileContactsController;
@property (nonatomic, strong) NSFetchedResultsController * fetchedFavoriteContactsController;

@property (nonatomic, strong) NSMutableArray * tableIndiciesDictionaries;
@property (weak, nonatomic) IBOutlet UIButton *backButton;


@end

@implementation ContactsVC

@synthesize viewCategorySelector;
@synthesize segmentedControl;
@synthesize searchBar;
@synthesize tableView;
@synthesize searching;
@synthesize tableIndiciesDictionaries;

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
    
    [self.searchBar resignFirstResponder];
    [self.searchBar setImage:[UIImage imageNamed:@"icon_search_white"] forSearchBarIcon:UISearchBarIconSearch state:UIControlStateNormal];
    UITextField *fieldSearch = [self.searchBar valueForKey:@"searchField"];
    fieldSearch.textColor = [UIColor whiteColor];
    fieldSearch.tintColor = [UIColor whiteColor];
    fieldSearch.backgroundColor = [UIColor blackColor];
    
    if( self.inCallMode) {
        self.navigationItem.title = @"";
        self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView: self.backButton];
        self.navigationItem.rightBarButtonItem = nil;
        [self.segmentedControl setHidden:YES];
        [self.searchBar setHidden:NO];
        [self.searchBar becomeFirstResponder];
    }else{
        self.searchBar.hidden = YES;
    }
    
    if( [[[UIDevice currentDevice] systemVersion] floatValue] >= 7.0  )
    {
        if( self.navigationItem.leftBarButtonItem )
        {
            UIBarButtonItem * negativeSpacer = [[UIBarButtonItem alloc ] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil];
            negativeSpacer.width = -8;
            [self.navigationItem setLeftBarButtonItems:@[negativeSpacer, self.navigationItem.leftBarButtonItem]];
        }
    }
    
    UIColor * color = nil;
    if( [self.navigationController.navigationBar respondsToSelector:@selector(barTintColor) ])
    {
        color = self.navigationController.navigationBar.barTintColor;
    }
    else
    {
        color = self.navigationController.navigationBar.tintColor;
    }
    if( color )
        self.searchBar.backgroundColor = color;
    
    
    
    
    // Do any additional setup after loading the view.
    expandedSectionsArray = @[ [NSMutableIndexSet new], [NSMutableIndexSet new], [NSMutableIndexSet new], [NSMutableIndexSet new] ];
    
    [self.tableView registerNib:[UINib nibWithNibName:@"ContactTableViewCell" bundle:nil] forCellReuseIdentifier:kContactCell];
    [self.tableView registerNib:[UINib nibWithNibName:@"GroupContactTableViewCell" bundle:nil] forCellReuseIdentifier:kGroupContactCell];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    
    self.searching = NO;
    
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    self.fetchedGroupsController = [[FetchedResultsManager sharedManager] fetchedGroupsController];
    self.fetchedGroupsController.delegate = self;
    
    self.fetchedMobileContactsController = [[FetchedResultsManager sharedManager] fetchedVcardsForCategory: kMobileContactType];
    self.fetchedMobileContactsController.delegate = self;
    
    self.fetchedFavoriteContactsController = [[FetchedResultsManager sharedManager] fetchedFavoriteVcards];
    self.fetchedFavoriteContactsController.delegate = self;
    
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector:@selector(onOnlineContactsChanged:)
                                                 name: kNotificationOnlineContactsChanged object:nil];
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector:@selector(onPresenceStatusChanged:)
                                                 name: kNotificationPresenceStatusChanged
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(onDatabaseUpdate:)
                                                 name:kContactsDidChangeNotification
                                               object:nil];
    
    // if we've got an error from login logic
    if ([[SettingsManager sharedSettingsManager] loginErrorCode] != nil) {
        [[NSNotificationCenter defaultCenter] postNotificationName:kNotificationAccountStatusProblem object:[[SettingsManager sharedSettingsManager] loginErrorCode]];
        [SettingsManager sharedSettingsManager].loginErrorCode = nil;
    }
    
    CGFloat systemVersion = [[[UIDevice currentDevice] systemVersion] floatValue];
    if( systemVersion < 7.0 ){
        [self.segmentedControl setTintColor:[UIColor whiteColor]];
    }
    
    [self presetLocalisation];
    [self presetStyle];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.viewCategorySelector setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setBackgroundColor:StyleApp.navigationColor];
    // keep this comment here
    // See updateEmptyTableView for text color explanation
    // [self.infoTextView setTextColor:StyleApp.defaultTextColor];
    [self.emptyTableView setBackgroundColor:StyleApp.navigationColor];
}

- (void) presetLocalisation {
    [self setTitle:NSLocalizedString(@"Contacts", @"Contacts")];
    [self.segmentedControl setTitle:NSLocalizedString(@"ContactsATS", @"ATS") forSegmentAtIndex:0];
    [self.segmentedControl setTitle:NSLocalizedString(@"ContactsMobile", @"Mobile") forSegmentAtIndex:1];
    [self.segmentedControl setTitle:NSLocalizedString(@"ContactsOnline", @"Online") forSegmentAtIndex:2];
}

- (IBAction)onBackButtonClick:(id)sender
{
    [self dismissViewControllerAnimated:YES completion:  nil];
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver: self];
}

-(void)viewWillAppear:(BOOL)animated
{
    [self.segmentedControl setSelectedSegmentIndex:selectedSegmentIndex];
    
    if ([[AppDelegate shared] needToReloadContacts]) {
        [self refreshTableData];
        [[AppDelegate shared] setNeedToReloadContacts:NO];
    }
    
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    self.tabBarController.tabBar.hidden = NO;
    
    [self refreshTableData];
}

- (void) viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
}

- (NSString *) searchString
{
    return self.searchBar.text;
}

- (NSMutableIndexSet *) expandedSections
{
    return [expandedSectionsArray objectAtIndex:self.segmentedControl.selectedSegmentIndex];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) onSectionTap: (id) sender
{
    UITapGestureRecognizer * gesture = (UITapGestureRecognizer *) sender;
    UITableViewCell * cell = (UITableViewCell *)[gesture.view.subviews lastObject];
    
    UIButton * b = (UIButton *)[cell viewWithTag:DisclosureButton];
    if( b) b.selected = !b.selected;
    
    NSInteger section = gesture.view.tag;
    BOOL currentlyExpanded = [self.expandedSections containsIndex:section];
    NSMutableArray * tmpArray = [NSMutableArray array];
    NSInteger rows;
    
    if ( currentlyExpanded )
    {
        rows = [self tableView:self.tableView numberOfRowsInSection:section];
        [self.expandedSections removeIndex:section];
    }
    else{
        [self.expandedSections addIndex: section];
        rows = [self tableView:self.tableView numberOfRowsInSection:section];
    }
    for( int i = 0; i< rows; i++)
    {
        NSIndexPath * ip =[NSIndexPath indexPathForRow:i inSection:section];
        [tmpArray addObject:ip];
    }
    
    if( currentlyExpanded)
    {
        [tableView deleteRowsAtIndexPaths:tmpArray withRowAnimation: UITableViewRowAnimationFade];
    }
    else{
        [tableView insertRowsAtIndexPaths:tmpArray withRowAnimation: UITableViewRowAnimationAutomatic];
    }
}

- (void) showSearchBar
{
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle: NSLocalizedString(@"Cancel",@"Cancel") style:UIBarButtonItemStyleDone target:self action:@selector(onClick:)];
    
    [UIView transitionWithView:self.viewCategorySelector
                      duration:0.5
                       options:UIViewAnimationOptionTransitionFlipFromBottom
                    animations:^()
     {
         [self.segmentedControl setHidden:YES];
         [self.searchBar setHidden:NO];
        [self.searchBar setImage:[UIImage imageNamed:@"SearchButton"] forSearchBarIcon:UISearchBarIconSearch state:UIControlStateNormal];

     }
                    completion:^(BOOL finished){
                        [self.searchBar becomeFirstResponder];
                    } ];
}

- (void) hideSearchBar
{
    

    
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemSearch target:self action:@selector(onClick:)];
    [UIView transitionWithView:self.viewCategorySelector
                      duration:0.5
                       options:UIViewAnimationOptionTransitionFlipFromBottom
                    animations:^()
     {
        
         [self.searchBar setHidden:YES ];

         [self.segmentedControl setHidden:NO];
        
     }
                    completion:^(BOOL finished){
                        UITextField *fieldSearch = [self.searchBar valueForKey:@"searchField"];
                        [fieldSearch resignFirstResponder];
                    } ];
}

- (IBAction) onGroupCallTap: (id) sender {
    
    if ([[[sender superview] superview] isKindOfClass:[GroupContactTableViewCell class]]) {
        GroupContactTableViewCell* cell = (GroupContactTableViewCell*) [[sender superview] superview];
        NSString * uri = cell.phoneButton.titleLabel.text;
        
        [[AppDelegate shared].voip makeCall: uri withVideo: NO];
    }
}

// Segmented control click is called here
- (IBAction) onClick: (id) sender
{
    if( sender == self.segmentedControl)
    {
        selectedSegmentIndex = self.segmentedControl.selectedSegmentIndex;
        [self drawContactsUI];
    }
    
    if( sender == self.navigationItem.rightBarButtonItem )
    {
        if( [self.navigationItem.rightBarButtonItem.title isEqualToString:NSLocalizedString(@"Cancel",@"Cancel")]==NO )
        {
            [self showSearchBar];
        }
        else
        {
            [self searchBarCancelButtonClicked: self.searchBar];
        }
        return ;
    }
}

// Move this part to presenter later
- (void) drawContactsUI {
    {
        [self refreshTableData];
        BOOL hidden = YES;
        if( self.segmentedControl.selectedSegmentIndex == ATC)
        {
            hidden = NO;
        }
        else
        {
            hidden = YES;
        }
    }
}

- (IBAction)onSetings:(id)sender {
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:UIApplicationOpenSettingsURLString]];
}

// called before touchesBegan:withEvent: is called on the gesture recognizer for a new touch. return NO to prevent the gesture recognizer from seeing this touch
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch
{
    if( [touch.view isKindOfClass:[UIButton class] ])
    {
        return NO;
    }
    return YES;
}

#pragma mark - Table view delegate
- (CGFloat)tableView:(UITableView *)tableView_ heightForHeaderInSection:(NSInteger)section
{
    if( [self allowsSectionTap]==NO || self.searching == YES ) {
        return 0;
    }
    else {
        return defaultTableRowHeight;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return defaultTableRowHeight;
}

- (UIView *)tableView:(UITableView *)tableView_ viewForHeaderInSection:(NSInteger)section
{
    if( self.searching == YES) {
        return nil;
    }
    
    GroupContactTableViewCell * cell = [self.tableView dequeueReusableCellWithIdentifier:kGroupContactCell];
    
    if( cell)
    {
        UIView* resultView = [ContactsPresenter.sharedPresenter presetContactsHeaderView:cell ShouldDislosureBeSelected:![self.expandedSections containsIndex:section] AllowsSectionTap:[self allowsSectionTap] IsATC:[self.segmentedControl selectedSegmentIndex] == ATC GroupType:[self.fetchedGroupsController.fetchedObjects objectAtIndex:section] andTag:section];
        
        if ([self allowsSectionTap]) {
            UITapGestureRecognizer * tagRecognizer = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSectionTap:)];
            tagRecognizer.cancelsTouchesInView = NO;
            tagRecognizer.delegate = self;
            [resultView addGestureRecognizer:tagRecognizer];
        }
        
        if (!cell.groupCallButton.hidden) {
            [cell.groupCallButton addTarget:self action:@selector(onGroupCallTap:) forControlEvents:UIControlEventTouchDown];
            [cell.phoneButton addTarget:self action:@selector(onGroupCallTap:) forControlEvents:UIControlEventTouchDown];
        }
        
        return resultView;
    }
    return cell;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView_
{
    
    /* the method is always called after table update */
    [self updateEmptyTableView];
    
    switch( [self.segmentedControl selectedSegmentIndex] )
    {
        case ATC:
        {
            if( self.searching == NO )
            {
                return [self.fetchedGroupsController.fetchedObjects count];
            }
            else
            {
                return 1;
            }
        }
            break;
        default:
            return 1;
            break;
    }
    return 0;
}

- (BOOL) allowsSectionTap
{
    if ([self.tableView numberOfSections] > 1) {
        return YES;
    }
    else {
        return NO;
    }
}

- (NSInteger)tableView:(UITableView *)tableView_ numberOfRowsInSection:(NSInteger)section
{
    BOOL allowsSectionTap = NO;
    if( self.searching == NO)
    {
        allowsSectionTap = [self allowsSectionTap];
    }
    
    if( allowsSectionTap && [self.expandedSections containsIndex:section] == NO )
    {
        return 0;
    }
    
    switch( [self.segmentedControl selectedSegmentIndex] )
    {
        case ATC:
            if( self.searching == NO )
            {
                GroupType * group = [self.fetchedGroupsController.fetchedObjects objectAtIndex:section];
                return [group.participants count] ; //return number of participants
            }
            else
                return [[[self.fetchedFilteredContactsController sections] objectAtIndex:section] numberOfObjects];
        case Mobile:
            return [[[self.fetchedMobileContactsController sections] objectAtIndex:section] numberOfObjects];
        case Online:
        {
            AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
            if( self.searching == NO )
            {
                return [appDelegate.impp.onlineContacts count];
            }
            else
            {
                return [appDelegate.impp.filteredOnlineContacts count];
            }
        }
        case Favorites:
            return  [[[self.fetchedFavoriteContactsController sections] objectAtIndex: section] numberOfObjects];
        default:
            break;
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView_ cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    NSString * identifier = kContactCell;
    NSString * title = @"Undefined";
    Vcard * vcard = nil;
    NSDictionary * dict = nil;
    NSString * impp = nil;
    
    switch( [self.segmentedControl selectedSegmentIndex] )
    {
        case ATC:
        {
            if( self.searching == NO )
            {
                GroupType * group = [self.fetchedGroupsController.fetchedObjects objectAtIndex:indexPath.section];
                vcard = [group.participants objectAtIndex:indexPath.row];
            }
            else
                vcard = [self.fetchedFilteredContactsController objectAtIndexPath:indexPath];
            
            title = vcard.fullName;
            impp = vcard.imppUri;
            identifier = kContactCell;
        }
            break;
        case Mobile:
        {
            vcard = [self.fetchedMobileContactsController objectAtIndexPath: indexPath];
            title = vcard.fullName;
            impp = vcard.imppUri;
            identifier = kContactCell;
        }
            break;
        case Online:
        {
            
            if( self.searching )
            {
                dict = [appDelegate.impp.filteredOnlineContacts objectAtIndex: indexPath.row];
            }
            else
            {
                dict = [appDelegate.impp.onlineContacts objectAtIndex: indexPath.row];
            }
            NSAssert(dict!=Nil, @"Must have impp dictionary here");
            if( dict)
            {
                impp = dict[kImppDictionaryUri];
                vcard = [DBManager.sharedManager individualForImpp: impp ];
                if( vcard.fullName)
                    title = vcard.fullName;
                else
                    title = impp;
                identifier = kContactCell;
            }
        }
            break;
        case Favorites:
        {
            vcard = [self.fetchedFavoriteContactsController objectAtIndexPath: indexPath];
            title = vcard.fullName;
            impp = vcard.imppUri;
            identifier = kContactCell;
            
            break;
        }
        default:
            break;
    }
    
    NSAssert( ![title isEqualToString:@"Undefined"], @"Undefined contact");
    
    UITableViewCell *cell;
    if( self.searching == NO)
    {
        if ([identifier isEqualToString:kContactCell]) {
            ContactTableViewCell* contactCell = [self.tableView dequeueReusableCellWithIdentifier:identifier forIndexPath:indexPath];
            [[ContactsPresenter sharedPresenter] setContactCell:contactCell withVcard:vcard];
            return contactCell;
        }
        else if( [self.tableView respondsToSelector:@selector(dequeueReusableCellWithIdentifier:forIndexPath:)])
        {
            cell = [self.tableView dequeueReusableCellWithIdentifier:identifier forIndexPath:indexPath];
        }
        else {
            cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
        }
    }
    else
    {
        // searching
        if( [self.tableView respondsToSelector:@selector(dequeueReusableCellWithIdentifier:forIndexPath:)])
        {
            ContactTableViewCell* contactCell = [self.tableView dequeueReusableCellWithIdentifier:identifier forIndexPath:indexPath];
            if(vcard)
            {
                [[ContactsPresenter sharedPresenter] setContactCell:contactCell withVcard:vcard WithSearchString:self.searchBar.text];
                //            [self configureFoundCell:cell withVcard:vcard];
                return contactCell;
            }
        }
        else
            cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
        return cell;
    }
    
    return cell;
}

- (IndividualType *) tableView:(UITableView *)tableView_ vcardForIndexPath:(NSIndexPath *)indexPath
{
    IndividualType * vcard = nil;
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    switch( [self.segmentedControl selectedSegmentIndex] )
    {
        case Favorites:
            vcard = [self.fetchedFavoriteContactsController objectAtIndexPath: indexPath];
            break;
        case ATC:
            if( self.searching == NO )
            {
                GroupType * group = [self.fetchedGroupsController.fetchedObjects objectAtIndex:indexPath.section];
                vcard = [group.participants objectAtIndex:indexPath.row];
            }
            else
                vcard = [self.fetchedFilteredContactsController objectAtIndexPath:indexPath];
            break;
        case Mobile:
            vcard = [self.fetchedMobileContactsController objectAtIndexPath: indexPath];
            break;
        case Online:
        {
            NSDictionary * dict = nil;
            if( self.searching == YES)
                dict = [appDelegate.impp.filteredOnlineContacts objectAtIndex: indexPath.row];
            else
                dict = [appDelegate.impp.onlineContacts objectAtIndex: indexPath.row];
            
            NSAssert( dict!=nil, @"Must have result here");
            NSString * impp = dict[kImppDictionaryUri];
            vcard = [DBManager.sharedManager individualForImpp: impp ];
        }
            break;
        default:
            break;
    }
    return vcard;
}


- (void) tableView:(UITableView *)tableView_ didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell * cell = [tableView_ cellForRowAtIndexPath:indexPath];
    [tableView_ deselectRowAtIndexPath:indexPath animated:YES];
    
    if([cell.reuseIdentifier isEqualToString:kContactCell])
    {
        IndividualType * vcard = [self tableView:tableView_ vcardForIndexPath:indexPath];
        if( vcard ){
            [self performSegueWithIdentifier: kContactDetailsSegueStoryboardID sender:vcard.objectID];

        }
    }
}

#pragma mark - Navigation
// In a story board-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
    if( [[segue identifier] isEqualToString: kContactDetailsSegueStoryboardID])
    {
        ContactDetailsViewController * vc = (ContactDetailsViewController*) [segue destinationViewController];
        
        if (vc) {
            vc.objectID = sender;
        }
    }
    else if( [[segue identifier] isEqualToString: kContactCreateSegueStoryboardID])
    {
//        NewContactViewController * vc = [segue destinationViewController];
//        //set contact details
//        (void) vc;
    }
    
}

//// Called when the user selects Save or Cancel. If the new person was saved, person will be
//// a valid person that was saved into the Address Book. Otherwise, person will be NULL.
//// It is up to the delegate to dismiss the view controller.
- (void)controllerDidChangeContent:(NSFetchedResultsController *)controller
{
    /* reload contact browswer data */
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.tableView reloadData];
    });
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar_
{
    [searchBar_ resignFirstResponder];
}

- (void) searchBarCancelButtonClicked:(UISearchBar *)searchBar_
{
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    DDLogDebug(@"ContactVC | Cancel Button Clicked: Search terminated");
    [searchBar_ resignFirstResponder];
    
    self.searchBar.text = @"";
    
    [appDelegate.impp filterWithSearchString: nil];
    self.fetchedFilteredContactsController = nil;
    self.fetchedMobileContactsController.fetchRequest.predicate = [[DBHelper sharedHelper] predicateVcardsForCategory: kMobileContactType];
    self.fetchedFavoriteContactsController.fetchRequest.predicate = [[DBHelper sharedHelper] predicateFavoriteVcards];

    self.searching = NO;
    [self refreshTableData];
    [self hideSearchBar];
}



- (void) refreshTableData
{
    NSError * error;
    switch( self.segmentedControl.selectedSegmentIndex )
    {
        case Online:{
            AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
            [appDelegate.impp filterWithSearchString: self.searchString];
        }
            break;
        case ATC:
            if( self.searching ) {
                [self.fetchedFilteredContactsController performFetch: &error];
            }
            else {
                [self.fetchedGroupsController performFetch: &error];
            }
            break;
        case Mobile:
            [self.fetchedMobileContactsController performFetch: &error];
            break;
        case Favorites:
            [self.fetchedFavoriteContactsController performFetch: &error];
            break;
        default:
            break;
    }
    
    [self.tableView reloadData];
}



- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText
{
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    if( [searchText length])
    {
        self.searching = YES;
    }
    else
    {
        self.searching = NO;
        // yep, that's a crutch
        [self onClick:searchBar];
        return;
    }
    switch ([self.segmentedControl selectedSegmentIndex])
    {
        case Mobile:
            self.fetchedMobileContactsController.fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredVcards: searchText forCategory: kMobileContactType];
            break;
        case Favorites:
        {
            self.fetchedFavoriteContactsController.fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredFavoriteVcards: searchText];
        }
            break;
        case ATC:
        {
            self.fetchedFilteredContactsController = [[FetchedResultsManager sharedManager] fetchedVcardsWithSearchString: self.searchString];
            self.fetchedFilteredContactsController.delegate = self;
        }
            break;
        case Online:
            [appDelegate.impp filterWithSearchString: searchText];
            break;
        default:
            break;
    }
    [self refreshTableData];
}

- (void) onOnlineContactsChanged: (NSNotification *) notification
{
    if( [self.segmentedControl selectedSegmentIndex] == Online)
    {
        [self.tableView reloadData];
        //DDLogDebug(@"reloadData");
    }
}

-(void) onDatabaseUpdate: (NSNotification *) notification{
    for( NSMutableIndexSet * set in expandedSectionsArray){
        [set removeAllIndexes];
    }
    [self refreshTableData];
    [self drawContactsUI];
}

- (void) onPresenceStatusChanged: (NSNotification *) notification
{
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    NSDictionary * imppDictionary = [notification object];
    NSMutableArray * indexPaths = [NSMutableArray new];
    switch( [self.segmentedControl selectedSegmentIndex] )
    {
        case Favorites:
        {
            IndividualType * vcard = [DBManager.sharedManager individualForImpp: imppDictionary[ kImppDictionaryUri]];
            if( vcard )
            {
                NSIndexPath * indexPath = [self.fetchedFavoriteContactsController indexPathForObject: vcard];
                if( indexPath)
                    [indexPaths addObject: indexPath];
            }
        }
            break;
        case ATC:
        {
            IndividualType * vcard = [DBManager.sharedManager individualForImpp: imppDictionary[ kImppDictionaryUri]];
            if(self.searching)
            {
                NSIndexPath * indexPath = [self.fetchedFilteredContactsController indexPathForObject:vcard];
                if( indexPath )
                    [indexPaths addObject: indexPath ];
            }
            else
            {
                for( GroupType * group in vcard.groups)
                {
                    NSInteger section = [self.fetchedGroupsController.fetchedObjects indexOfObject:group];
                    if( [self.expandedSections containsIndex: section])
                    {
                        NSInteger row = [group.participants indexOfObject:vcard];
                        NSIndexPath * indexPath = [NSIndexPath indexPathForRow: row inSection: section];
                        if(indexPath)
                            [indexPaths addObject: indexPath ];
                    }
                }
            }
        }
            break;
        case Online:
            if( self.searching )
            {
                NSIndexPath * indexPath = [NSIndexPath indexPathForRow:[appDelegate.impp.filteredOnlineContacts indexOfObject:imppDictionary] inSection:0];
                if( indexPath )
                    [indexPaths addObject: indexPath ];
            }
            else
            {
                if (appDelegate.impp.onlineContacts != nil) {
                    if (appDelegate.impp.onlineContacts.count > 0) {
                        NSIndexPath * indexPath = [NSIndexPath indexPathForRow:[appDelegate.impp.onlineContacts indexOfObject:imppDictionary] inSection:0];
                        if( indexPath )
                            [indexPaths addObject: indexPath ];
                    }
                }
            }
            break;
            
        default:
            break;
    }
    if([indexPaths count])
        [self.tableView reloadRowsAtIndexPaths: indexPaths withRowAnimation:UITableViewRowAnimationAutomatic];
}

- (void) scrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    [self.searchBar resignFirstResponder];
}

- (void) updateEmptyTableView
{
    AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    if( [self.segmentedControl selectedSegmentIndex] == Online &&
       (appDelegate.impp.onlineContacts.count == 0)
       ){
        self.setting.hidden = YES;
        
        [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"ShowStatusInfo", @"ShowStatusInfo")];
    }
    else if ([self.segmentedControl selectedSegmentIndex] == Mobile && self.fetchedMobileContactsController.fetchedObjects.count == 0) {
        
        BOOL isGranted = [[NSUserDefaults standardUserDefaults] boolForKey:@"ContactGranted"];
        if (!isGranted) {
            self.setting.hidden = NO;
            [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"ShowMobileContacts", @"ShowMobileContacts")];
        }
        else {
            if (searching == YES) {
                [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"ContactNotFound", @"ContactNotFound")];
            }
        }
        
    }
    else if ([self.segmentedControl selectedSegmentIndex] == Favorites && self.fetchedFavoriteContactsController.fetchedObjects.count == 0) {
        
        if (searching == YES) {
            [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"ContactNotFound", @"ContactNotFound")];
        }
        else {
            self.setting.hidden = YES;
            
            [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"AddToFavouritesInfo", @"AddToFavouritesInfo")];
        }
    }
    // check if there are no fetched objects from search
    else if (searching == YES && [self.segmentedControl  selectedSegmentIndex] == ATC && [self.fetchedFilteredContactsController fetchedObjects].count == 0) {
         [self switchTableViewWithEmptyStatus:YES withMessageText:NSLocalizedString(@"ContactNotFound", @"ContactNotFound")];
    }
    else {
        [self switchTableViewWithEmptyStatus:NO withMessageText:nil];
    }
}

- (void) switchTableViewWithEmptyStatus: (BOOL) isEmpty withMessageText: (NSString*) string {
    if (isEmpty) {
        self.infoTextView.text = string;
        // change text color here, otherwise it won't work on early os versions
        if ([self.infoTextView textColor] != StyleApp.defaultTextColor) {
            [self.infoTextView setTextColor:StyleApp.defaultTextColor];
        }
        
        [self.emptyTableView setHidden:NO];
        [self.tableView setHidden:YES];
    }
    else {
        [self.emptyTableView setHidden:YES];
        [self.tableView setHidden:NO];
    }
}

@end

