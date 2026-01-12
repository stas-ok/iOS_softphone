//
//  AccountTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "AccountTableViewController.h"

@interface AccountTableViewController ()

@end

@implementation AccountTableViewController {
    UITapGestureRecognizer* singleFingerTap;
    
    double delta;
    BOOL wasKeyboardMoved;
}

@synthesize isEditingEnabled, settingsPresenter, oldAccountModel, currentAccountModel, currentFirstResponder;

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = NSLocalizedString(@"Account", @"Account");
    [self.tableView registerNib:[UINib nibWithNibName:@"SwitcherTableViewCell" bundle:nil] forCellReuseIdentifier:@"switcher"];
    [self.tableView registerNib:[UINib nibWithNibName:@"EditableDetailTableViewCell" bundle:nil] forCellReuseIdentifier:@"editable"];
    [self.tableView registerNib:[UINib nibWithNibName:@"CommonTableViewCell" bundle:nil] forCellReuseIdentifier:@"transport"];
    [self.tableView registerNib:[UINib nibWithNibName:@"PasswordTableViewCell" bundle:nil] forCellReuseIdentifier:@"password"];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    settingsPresenter = [[SettingsPresenter alloc] init];

    // Remove bottom white lines
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.tableView];
    
    singleFingerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [singleFingerTap setNumberOfTapsRequired:1];
    singleFingerTap.delegate = self;
    
    if (singleFingerTap != nil) {
        [self.view addGestureRecognizer:singleFingerTap];
    }
    
    [self addEditButton];
    [self presetStyle];
}

- (void) presetStyle {
    // background color is set in IB and won't work if set programmatically
    // keep this comment here
    // hours wastes for trying to set color programmatically: 3
    [self.tableView setBackgroundColor:StyleApp.navigationColor];
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
}

// update after navigation
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData]; // to reload selected cell
}

-(void)viewDidAppear:(BOOL)animated
{
    // Register notification when the keyboard will be show
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    
    // Register notification when the keyboard will be hide
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source
- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [settingsPresenter setSettingsHeaderStyle:view];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return NSLocalizedString(@"SIP Authorization credentials", @"SIP Authorization credentials");
    }
    else {
        return NSLocalizedString(@"Additional parameters", @"Additional parameters");
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return defaultTableRowHeight;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return defaultTableRowHeight;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        if (indexPath.row != 2) {
            EditableDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"editable" forIndexPath:indexPath];
            
            //     Configure the cell...
            if (cell != nil) {
                if (indexPath.row == 0) {
                    cell.labelTitle.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsDomain", @"domain")];
                    [cell.labelTitle setHidden:NO];
                    if (isEditingEnabled) {
                        cell.textFieldDetail.text = currentAccountModel.domain;
                    }
                    else {
                        cell.textFieldDetail.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipDomain]];
                    }
                    cell.textFieldDetail.placeholder = NSLocalizedString(@"settingsDomain", @"domain");
                    cell.tag = 0;
                    
                    [settingsPresenter setDetailCellStyle:cell];
                    cell.textFieldDetail.delegate = self;
                    [cell.textFieldDetail addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
                    return cell;
                }
                else if (indexPath.row == 1) {
                    cell.labelTitle.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsLogin", @"login")];
                    [cell.labelTitle setHidden:NO];
                    if (isEditingEnabled) {
                        cell.textFieldDetail.text = currentAccountModel.login;
                    }
                    else {
                        cell.textFieldDetail.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipLogin]];
                    }
                    cell.textFieldDetail.placeholder = NSLocalizedString(@"settingsLogin", @"login");
                    cell.tag = 1;
                    
                    [settingsPresenter setDetailCellStyle:cell];
                    cell.textFieldDetail.delegate = self;
                    [cell.textFieldDetail addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
                    return cell;
                }
            }
        }
        else {
            PasswordTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"password" forIndexPath:indexPath];
            
            cell.titleLabel.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsPassword", @"password")];
            [cell.titleLabel setHidden:NO];
            if (isEditingEnabled) {
                cell.detailTextField.text = currentAccountModel.password;
            }
            else {
                cell.detailTextField.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipPassword]];
            }
            cell.detailTextField.placeholder = NSLocalizedString(@"settingsPassword", @"password");
            cell.tag = 2;
            [cell.showPasswordButton addTarget:self action:@selector(showPasswordButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
            
            [settingsPresenter setPasswordCell:cell];
            cell.detailTextField.delegate = self;
            [cell.detailTextField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
            return cell;
        }
    }
    else {
        if (indexPath.row==0) {
            EditableDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"editable" forIndexPath:indexPath];
            if (cell != nil) {
                cell.labelTitle.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsPort", @"port")];
                if (isEditingEnabled) {
                    cell.textFieldDetail.text = currentAccountModel.sipPort;
                }
                else {
                    cell.textFieldDetail.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipPort]];
                }
                cell.tag = 3;
            }
            [settingsPresenter setDetailCellStyle:cell];
            cell.textFieldDetail.delegate = self;
            return cell;
        }
        else if (indexPath.row==1) {
            
            EditableDetailTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"editable" forIndexPath:indexPath];
            if (cell != nil) {
                cell.labelTitle.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsRegistrationPeriod", @"registration period")];
                if (isEditingEnabled) {
                    cell.textFieldDetail.text = currentAccountModel.sipExpiry;
                }
                else {
                    cell.textFieldDetail.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipExpiry]];
                }
            }
            [settingsPresenter setDetailCellStyle:cell];
            cell.textFieldDetail.delegate = self;
            cell.tag = 4;
            return cell;
        }
        else {
            CommonTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"transport" forIndexPath:indexPath];
            if (cell != nil) {
                cell.titleLabel.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsTransportProtocol", @"Transport protocol")];
                if (isEditingEnabled) {
                    cell.detailLabel.text = currentAccountModel.sipTransport;
                }
                else {
                    cell.detailLabel.text = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipTransport]];
                }
                [settingsPresenter setCommonCellStyle:cell];
                cell.tag = 5;
            }
            return cell;
        }
    }
    
    // is never called, but XCode doesn't understand that
    return nil;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    ////////////////////////////////////////////////////////////
    // Set cell edges MUST be called here and not in
    // cellForRowAtIndexpath or it won't work on some devices
    ////////////////////////////////////////////////////////////
    [settingsPresenter setCellEdges:cell forTableView:tableView andIndexPath:indexPath];
}

// This is not called due to gesture recognizer
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    // will not be called
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    return isEditingEnabled;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    currentFirstResponder = textField;
}

- (void)textFieldDidChange:(UITextField *)textField
{
    if ( [[[textField superview] superview] isKindOfClass:[EditableDetailTableViewCell class]]) {
        EditableDetailTableViewCell* cell = (EditableDetailTableViewCell*) [[textField superview] superview];
        
        if (cell) {
            if (!cell.labelTitle.hidden) {
                if ([textField.text isEqualToString:@""]) {
                    [cell.labelTitle setHidden:YES];
                }
            }
            else {
                if (![textField.text isEqualToString:@""]) {
                    [cell.labelTitle setHidden:NO];
                }
            }
        }
    }
    else if ([[[textField superview] superview] isKindOfClass:[PasswordTableViewCell class]]) {
        PasswordTableViewCell* cell = (PasswordTableViewCell*) [[textField superview] superview];
    
        if (cell) {
            if (!cell.titleLabel.hidden) {
                if ([textField.text isEqualToString:@""]) {
                    [cell.titleLabel setHidden:YES];
                }
            }
            else {
                if (![textField.text isEqualToString:@""]) {
                    [cell.titleLabel setHidden:NO];
                }
            }
        }
    }
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    // define which textfield it is
    UITableViewCell* parentCell = (UITableViewCell*)[[textField superview] superview]; // contentView->Cell
    if ([parentCell isKindOfClass:[UITableViewCell class]]) {
        switch (parentCell.tag) {
            case 0:
                currentAccountModel.domain = textField.text;
                break;
            case 1: currentAccountModel.login = textField.text;
                break;
            case 2: currentAccountModel.password = textField.text;
                break;
            case 3: currentAccountModel.sipPort = textField.text;
                break;
            case 4: currentAccountModel.sipExpiry = textField.text;
                break;
            default:
                break;
        }
    }
    else {
        DDLogDebug(@"Parent cell is nil, check if cast was executed correctly");
    }
}

- (IBAction)showPasswordButtonTapped:(UIButton*)sender {
    PasswordTableViewCell* parentCell = (PasswordTableViewCell*) [[sender superview] superview];
    if (parentCell != nil) {
        [settingsPresenter changePasswordSecureState:parentCell];
    }
}

- (IBAction)buttonEditTapped:(UIButton *)sender {
    // Start editing
    if(isEditingEnabled == NO)
    {
        oldAccountModel = [[AccountModel alloc] init];
        currentAccountModel = [[AccountModel alloc] init];
        
        [settingsPresenter fillAccountModelWithData:oldAccountModel];
        [settingsPresenter fillAccountModelWithData:currentAccountModel];
        
        UIBarButtonItem *buttonItemSave = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone
                                                                                        target:self
                                                                                        action:@selector(onSave:)];
        buttonItemSave.title = NSLocalizedString(@"Done", @"Done");
        self.navigationItem.rightBarButtonItem = buttonItemSave;
        
        
        UIBarButtonItem *buttonItemCancel = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel
                                                                                          target:self
                                                                                          action:@selector(onCancel:)];
        buttonItemCancel.title = NSLocalizedString(@"Cancel", @"Cancel");
        self.navigationItem.leftBarButtonItem = buttonItemCancel;
    }
    // end editing
    else
    {
        // you shouldn't actually be here, but whatever
    }
    
    isEditingEnabled = !isEditingEnabled;
    [self.tableView reloadData];
}

- (void) addEditButton {
    if (self.navigationItem.hidesBackButton){
        DDLogDebug(@"hidesBackButton -> YES");
    }else{
        DDLogDebug(@"hidesBackButton -> NO");
    }
    
    UIBarButtonItem *buttonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit
                                                                                target:self
                                                                                action:@selector(buttonEditTapped:)];
    buttonItem.tintColor = [UIColor whiteColor];
    buttonItem.title = NSLocalizedString(@"Edit", @"Edit");
    buttonItem.enabled = YES;
    self.navigationItem.rightBarButtonItem = buttonItem;
    
}

//////////////////////////////////
// Change account settings
// Login with a new acccount
// Restart the engine here
//////////////////////////////////
- (void) onSave: (id) sender {
    // save new account model to settings
    [self.view endEditing:YES];
    isEditingEnabled = NO;
    
    [self resignCurrentResponder];
    
    [Tools.shared setPlayConnect:YES];
    
    self.navigationItem.rightBarButtonItem = nil;
    self.navigationItem.leftBarButtonItem = nil;
    [self addEditButton];
    
    // Check if we actually changed something
    if (![currentAccountModel isEqual:oldAccountModel]) {
        [settingsPresenter fillSettingsStoreWithAccountModel:currentAccountModel];
        [SettingsManager.sharedSettingsManager saveSettings];
        
        [AppDelegate.shared.impp destroySubscribtion];
        
        // remove the contacts from the old account
        [[DBManager sharedManager] disposeContacts];
        
        NSString * login = [SettingsManager.sharedSettingsManager AccountSipLogin];
        NSString * domain = [SettingsManager.sharedSettingsManager AccountSipDomain];
        NSString * password = [SettingsManager.sharedSettingsManager AccountSipPassword];
#if DEBUG
        DDLogDebug(@"login - %@ : domain - %@ : password - %@",login ,domain, password);
#endif
        
        // restart the engine
        [[AppDelegate shared] restartVoip];
    }
}

- (void) onCancel: (id) sender {
    [settingsPresenter fillSettingsStoreWithAccountModel:oldAccountModel];
    [SettingsManager.sharedSettingsManager saveSettings];
    
    isEditingEnabled = NO;

    [self resignCurrentResponder];
    
    self.navigationItem.rightBarButtonItem = nil;
    self.navigationItem.leftBarButtonItem = nil;
    [self addEditButton];
    
    //[[Sip instance] runSip];
    [Tools.shared setPlayConnect:YES];
    [self.tableView reloadData];
}

- (void) resignCurrentResponder {
    if (currentFirstResponder != nil) {
        [currentFirstResponder resignFirstResponder];
        currentFirstResponder = nil;
    }
}

#pragma mark - gesture recognizer
// When user is printing message in textview tap outside of textview borders is interpreted as 'end'
- (void) handleSingleTap: (UITapGestureRecognizer*) recognizer {
    //Dismiss keyboard
    [[self view] endEditing:TRUE];
    
    // due to unsafe cast
    @try {
        UIView* view = recognizer.view;
        CGPoint loc = [recognizer locationInView:view];
        UIView* cellView = [view hitTest:loc withEvent:nil];
        UITableViewCell* cell = (UITableViewCell*)[cellView superview];
        
        if ([cell isKindOfClass:[UITableViewCell class]]) {
            if (cell.tag == 5) {
                if (isEditingEnabled) {
                    [self performSegueWithIdentifier:@"transportProtocol" sender:self];
                }
            }
            else if ([cell isKindOfClass:[EditableDetailTableViewCell class]]) {
                if (isEditingEnabled) {
                    EditableDetailTableViewCell* editableCell = (EditableDetailTableViewCell*) cell;
                    [editableCell.textFieldDetail becomeFirstResponder];
                }
            }
            else if ([cell isKindOfClass:[PasswordTableViewCell class]]) {
                if (isEditingEnabled) {
                    PasswordTableViewCell* pwdCell = (PasswordTableViewCell*) cell;
                    [pwdCell.detailTextField becomeFirstResponder];
                }
            }
        }
    }
    @catch(NSException* ex) {
        DDLogDebug(@"%@", ex.reason);
    }
}

#pragma mark - Keyboard
- (void) keyboardWillShow:(NSNotification *)note
{
    CGSize keyboardSize = [[note.userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue].size;
    double viewHeight = self.view.frame.size.height;
    double keyboardOffset = keyboardSize.height;
    
    UITableViewCell* cell = (UITableViewCell*) [[currentFirstResponder superview] superview];
    
    // offset is 1 per cell, 1 per section header
    double offset = (cell.tag <= 2)? (((cell.tag+2)*defaultTableRowHeight)) : ((cell.tag+3)*defaultTableRowHeight);
    double textfieldY = offset; // self.navigationItem.frame.size.height;
    double keyboardY = (viewHeight-keyboardOffset);
    double scrollableOffset = self.tableView.contentOffset.y;
    
    // Animate the current view out of the way
    if (textfieldY > keyboardY)
    {
        delta = textfieldY - keyboardY - scrollableOffset;
        [self setViewMovedUp:YES onOffset:delta];
        wasKeyboardMoved = YES;
    }
}

- (void)keyboardWillHide:(NSNotification *)n
{
    if (wasKeyboardMoved) {
        [self setViewMovedUp:NO onOffset:delta];
        
        wasKeyboardMoved = NO;
    }
}

//method to move the view up/down whenever the keyboard is shown/dismissed
-(void)setViewMovedUp:(BOOL)movedUp onOffset: (double) offset
{
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationDuration:0.3]; // if you want to slide up the view
    
    CGRect rect = self.view.frame;
    if (movedUp)
    {
        // 1. move the view's origin up so that the text field that will be hidden come above the keyboard
        // 2. increase the size of the view so that the area behind the keyboard is covered up.
        rect.origin.y -= offset;
        rect.size.height += offset;
    }
    else
    {
        // revert back to the normal state.
        rect.origin.y += offset;
        rect.size.height -= offset;
    }
    self.view.frame = rect;
    
    [UIView commitAnimations];
}

#pragma mark - Navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"transportProtocol"]) {
        SelectableItemTableViewController* vc = (SelectableItemTableViewController*)segue.destinationViewController;
        
        if (vc != nil) {
            vc.listOfItems = [TransportProtocolEnum names];
            vc.type = @"transport protocol";
            vc.passedAccountModel = currentAccountModel;
        }
    }
}

@end
