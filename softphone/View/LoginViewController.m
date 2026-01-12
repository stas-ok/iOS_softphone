//
//  LoginViewController.m
//  softphone
//
//  Created by Anton Shavarin on 31/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "LoginViewController.h"

@interface LoginViewController ()

@end

@implementation LoginViewController {
    
    UITapGestureRecognizer* singleFingerTap;
    BOOL wasKeyboardMoved;
    double delta;
}

@synthesize settingsPresenter, currentTextField;
@synthesize accountModel;

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.scrollView setContentSize:CGSizeMake(self.view.frame.size.width, self.view.frame.size.height * 2.0)];
    // Gesture recognizer. Is used for checking is user done with text writing. I.e. tap outside of textview will be interpreted as 'end'
    singleFingerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleSingleTap:)];
    [singleFingerTap setNumberOfTapsRequired:1];
    singleFingerTap.delegate = self;
    
    if (singleFingerTap != nil) {
        [self.view addGestureRecognizer:singleFingerTap];
    }
    
    self.navigationItem.title = NSLocalizedString(@"Account", @"Account");
    self.tableView.delegate = self;
    self.tableView.dataSource = self;

    [self.tableView registerNib:[UINib nibWithNibName:@"EditableDetailTableViewCell" bundle:nil] forCellReuseIdentifier:@"editable"];
    [self.tableView registerNib:[UINib nibWithNibName:@"CommonTableViewCell" bundle:nil] forCellReuseIdentifier:@"transport"];
    [self.tableView registerNib:[UINib nibWithNibName:@"PasswordTableViewCell" bundle:nil]  forCellReuseIdentifier:@"password"];
    [self.buttonLogin setTitle:NSLocalizedString(@"Enter", @"Enter") forState:UIControlStateNormal];
    settingsPresenter = [[SettingsPresenter alloc] init];
    
    accountModel = [[AccountModel alloc] init];
    accountModel.domain = @"";
    accountModel.login = @"";
    accountModel.password = @"";
    accountModel.sipPort = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipPort]];
    accountModel.sipExpiry = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipExpiry]];
    accountModel.sipTransport = [NSString stringWithFormat:@"%@", [SettingsManager.sharedSettingsManager AccountSipTransport]];
    
    // Remove bottom white lines
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.tableView];
    [settingsPresenter setLoginButtonStyle: self.buttonLogin];
    [self presetStyle];
    [self localisationPreset];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    
    wasKeyboardMoved = NO;
}

// update after navigation
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.tableView reloadData]; // to reload selected cell
}

// Move this to presenter layer later
- (void) presetStyle {
    [self.mainView setBackgroundColor:StyleApp.navigationColor];
    [self.bottomView setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setBackgroundColor:StyleApp.navigationColor];
    [self.buttonLogin setBackgroundColor:StyleApp.redColorApp];
    [self.buttonLogin setTitleColor:StyleApp.defaultTextColor forState:UIControlStateNormal];
    [self.informationAboutPresenceLabel setTextColor:StyleApp.defaultTextColor];
    [self.informationAboutPresenceSwitch setTintColor:StyleApp.editControlColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
}

- (void) localisationPreset {
    [self.informationAboutPresenceLabel setText:NSLocalizedString(@"Information about presence", @"Information about presence")];
    [self.buttonLogin.titleLabel setText:NSLocalizedString(@"Connection", @"Connection")];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return defaultTableRowHeight;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return NSLocalizedString(@"SIP Authorization credentials", @"SIP Authorization credentials");
    }
    else {
        return NSLocalizedString(@"Additional parameters", @"Additional parameters");
    }
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [settingsPresenter setSettingsHeaderStyle:view];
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
                    cell.labelTitle.text = [NSString stringWithFormat:@"%@:", NSLocalizedString(@"settingsDomain", @"domain")];
                    [cell.labelTitle setHidden:YES];
                    cell.textFieldDetail.placeholder = NSLocalizedString(@"settingsDomain", @"domain");
                    cell.tag = 0;
                    
                    [settingsPresenter setDetailCellStyle:cell];
                    cell.textFieldDetail.delegate = self;
                    [cell.textFieldDetail addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
                    return cell;
                }
                else if (indexPath.row == 1) {
                    cell.labelTitle.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsLogin", @"login")];
                    [cell.labelTitle setHidden:YES];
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
            [cell.titleLabel setHidden:YES];
            cell.detailTextField.secureTextEntry = YES;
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
                cell.textFieldDetail.text = accountModel.sipPort;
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
                cell.textFieldDetail.text = accountModel.sipExpiry;
                cell.tag = 4;
            }
            [settingsPresenter setDetailCellStyle:cell];
            cell.textFieldDetail.delegate = self;
            return cell;
        }
        else {
            CommonTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:@"transport"];
            if (cell != nil) {
                cell.titleLabel.text = [NSString stringWithFormat:@"%@:",NSLocalizedString(@"settingsTransportProtocol", @"Transport protocol")];
                cell.detailLabel.text = accountModel.sipTransport;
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


- (IBAction)showPasswordButtonTapped:(id)sender {
    PasswordTableViewCell* parentCell = (PasswordTableViewCell*) [[sender superview] superview];
    if (parentCell != nil) {
        [settingsPresenter changePasswordSecureState:parentCell];
    }
}

- (IBAction)loginButtonTapped:(UIButton *)sender {
    // login logic
    // Search through textfields, check if there are values there
    BOOL hasError = false;
    
    for (UITableViewCell* cell in self.tableView.visibleCells) {
        if (cell.tag == 0) {
            EditableDetailTableViewCell* eCell = (EditableDetailTableViewCell*) cell;
            
            if (eCell != nil) {
                if ([eCell.textFieldDetail.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsDomain", @"domain"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
        else if (cell.tag == 1) {
            EditableDetailTableViewCell* eCell = (EditableDetailTableViewCell*) cell;
            
            if (eCell != nil) {
                if ([eCell.textFieldDetail.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsLogin", @"login"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
        else if (cell.tag == 2) {
            PasswordTableViewCell* eCell = (PasswordTableViewCell*) cell;
            
            if (eCell != nil) {
                if ([eCell.detailTextField.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsPassword", @"password"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
        else if (cell.tag == 3) {
            EditableDetailTableViewCell* eCell = (EditableDetailTableViewCell*) cell;
            
            if (eCell != nil) {
                if ([eCell.textFieldDetail.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsPort", @"port"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
        else if (cell.tag == 4) {
            EditableDetailTableViewCell* eCell = (EditableDetailTableViewCell*) cell;
            
            if (eCell != nil) {
                if ([eCell.textFieldDetail.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsRegistrationPeriod", @"registration period"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
        else if (cell.tag == 5) {
            if (cell != nil) {
                if ([cell.detailTextLabel.text isEqualToString: @""]) {
                    // alert
                    [[AlertViewPresenter sharedPresenter] showAlertWithTitle:NSLocalizedString(@"Warning", @"Warning") Message:[NSString stringWithFormat: @"%@ %@ %@", NSLocalizedString(@"Field", @"Field"), NSLocalizedString(@"settingsTransportProtocol", @"transport protocol"), NSLocalizedString(@"CannotBeEmpty", @"CannotBeEmpty")] ViewController:self];
                    hasError = true;
                    break;
                }
            }
        }
    }
    
    if (!hasError) {
        // save settings
        [SettingsAdapter.sharedAdapter fillSettingsStoreWithAccountModel:accountModel];
        [SettingsManager.sharedSettingsManager saveSettings];
        [[[AppDelegate shared] voip] runSip];
        
        // navigate to main vc
        UIStoryboard *sb = [UIStoryboard storyboardWithName:@"Main" bundle:nil];
        UITabBarController* tb = [sb instantiateViewControllerWithIdentifier:@"tabVC"];
        AppDelegate *appDelegate = [AppDelegate shared];
        appDelegate.window.rootViewController = tb;
        [tb setSelectedIndex:0];
        [UIView transitionWithView:appDelegate.window
                          duration:3.0
                           options:UIViewAnimationOptionTransitionCrossDissolve
                        animations:^{ appDelegate.window.rootViewController = tb;
            
        }
                        completion:nil];
    }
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

-(void)viewDidDisappear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void) keyboardWillShow:(NSNotification *)note
{
    CGSize keyboardSize = [[note.userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue].size;
    double viewHeight = self.view.frame.size.height;
    double keyboardOffset = keyboardSize.height;

    UITableViewCell* cell = (UITableViewCell*) [[currentTextField superview] superview];
    
    // offset is 1 per cell, 1 per section header
    double offset = (cell.tag <= 2)? (((cell.tag+2)*defaultTableRowHeight)) : ((cell.tag+3)*defaultTableRowHeight);
    double textfieldY = offset; // + self.navigationItem.frame.size.height
    double keyboardY = (viewHeight-keyboardOffset);
    double scrollableOffset = self.scrollView.contentOffset.y;
    
    // Animate the current view out of the way
    if (textfieldY > keyboardY)
    {
        // Check, if keyboard has been moved already
        if (delta != 0) {
            [self keyboardWillHide:nil];
        }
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
        delta = 0;
    }
}

//method to move the view up/down whenever the keyboard is shown/dismissed
-(void)setViewMovedUp:(BOOL)movedUp onOffset: (double) offset
{
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationDuration:0.3]; // if you want to slide up the view
    
    CGRect rect = self.contentView.frame;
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
    self.contentView.frame = rect;
    
    [UIView commitAnimations];
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    // define which textfield it is
    id bindingParentCell = [[textField superview] superview];
    if ([bindingParentCell isKindOfClass:[UITableViewCell class]]) {
        UITableViewCell* parentCell = (UITableViewCell*) [[textField superview] superview]; // contentView->Cell
        if (parentCell != nil) {
            switch (parentCell.tag) {
                case 0:
                    accountModel.domain = self.currentTextField.text;
                    break;
                case 1: accountModel.login = self.currentTextField.text;
                    break;
                case 2: accountModel.password = self.currentTextField.text;
                    break;
                case 3: accountModel.sipPort = self.currentTextField.text;
                    break;
                case 4: accountModel.sipExpiry = self.currentTextField.text;
                    break;
                default:
                    break;
            }
        }
        else {
            DDLogDebug(@"Login vc textFieldDidEndEditing: Parent cell is nil, check if cast was executed correctly");
        }
    }
    else {
        DDLogDebug(@"Login vc textFieldDidEndEditing: Parent cell cast failed");
    }
    
    self.currentTextField = nil;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    self.currentTextField = textField;
}

// remove keyboard when return is tapped
- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    if (textField != nil) {
        [textField resignFirstResponder];
    }
    return YES;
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
                [self performSegueWithIdentifier:@"transport" sender:self];
            }
            else if ([cell isKindOfClass:[EditableDetailTableViewCell class]]) {
                EditableDetailTableViewCell* editableCell = (EditableDetailTableViewCell*) cell;
                [editableCell.textFieldDetail becomeFirstResponder];
            }
        }
    }
    @catch(NSException* ex) {
        DDLogDebug(@"%@", ex.reason);
    }
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    // unregister for keyboard notifications while not visible.
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIKeyboardWillShowNotification
                                                  object:nil];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIKeyboardWillHideNotification
                                                  object:nil];
}

#pragma mark - Navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"transport"]) {
        SelectableItemTableViewController* vc = (SelectableItemTableViewController*)segue.destinationViewController;
        
        if (vc != nil) {
            vc.listOfItems = [TransportProtocolEnum names];
            vc.type = @"transport protocol";
            vc.passedAccountModel = accountModel;
        }
    }
}

@end
