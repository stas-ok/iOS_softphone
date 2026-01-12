//
//  SettingsTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 28/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SettingsTableViewController.h"
#import "CodecVC.h"

@interface SettingsTableViewController ()

@end

@implementation SettingsTableViewController {
    
    SettingsPresenter* settingsPresenter;
    BOOL isAlreadyInitialized;
    
}

//#if isDebug
int numberOfSections = 3; //4 // 5;
//#else
//const int numberOfSections = 3;
//#endif

- (void)viewDidLoad {
    [super viewDidLoad];
    settingsPresenter = [[SettingsPresenter alloc] init];
    self.title = NSLocalizedString(@"Settings", @"Settings");
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self presetStyle];
    [self.tableView.layer setMasksToBounds:YES];
    [self.tableView registerNib:[UINib nibWithNibName:@"EditableDetailTableViewCell" bundle:nil] forCellReuseIdentifier:@"editable"];
    
    if ([AppDelegate.shared isAccountChangeRequired]) {
        [AppDelegate.shared setIsAccountChangeRequired:NO];
        [self performSegueWithIdentifier:@"Account" sender:self];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    
    if (isDebug){
        numberOfSections = 4;
    }else{
        numberOfSections = 3;
    }
    // Crutch: Check if we've reaturned after 'back button' was used, if yes, then reload table data.
    // Used to show correct info if account was changed, an ugly solution, should redo this later.
    // For some reason self.isBeingPresented && self.isMovingToParentViewController are not working here
    if (!isAlreadyInitialized) {
        isAlreadyInitialized = YES;
    }
    else {
        [self.tableView reloadData];
    }
}

- (void) presetStyle {
    self.view.backgroundColor = StyleApp.navigationColor;
    self.tableView.backgroundColor = StyleApp.navigationColor;
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.tableViewWidthConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Table view data source
- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    [settingsPresenter setHeaderBackgroundColor:view];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return numberOfSections;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 2;
    }
    else if (section == 1)
    {
        return  isNeedVideo ? 2 : 1; // 2;
    }else if (section == 2){
        return 1;
    }else if (isDebug && section == 3){
        return 1;
    } else if (section == 4) {
        if ([SettingsManager.sharedSettingsManager useTestPushEnvironment]) {
            return 1;
        }
        else {
            return 0;
        }
    }
    else{
        return 0;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return defaultTableRowHeight;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            // messages
            UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"detail"];
            [settingsPresenter setCommonCellStyle:cell];
            cell.textLabel.text = NSLocalizedString(@"Voice mail", @"Voice mail");
            
            NSUInteger count = [Sip.instance voiceMessages];
            [settingsPresenter showNewMessages:count inCell:cell];
            
            return cell;
        }
        // Account
        else {
            UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"detail"];
            [settingsPresenter setCommonCellStyle:cell];
            
            cell.textLabel.text = NSLocalizedString(@"Account", @"Account");
            cell.detailTextLabel.text = [NSString stringWithFormat:@"%@@%@",
                                         [SettingsManager.sharedSettingsManager AccountSipLogin],
                                         [SettingsManager.sharedSettingsManager
                                          AccountSipDomain]];
            
            if (AppDelegate.shared.voip.statusSip != SipRegistrationOffline) {
                [cell.detailTextLabel setTextColor:StyleApp.greenColor];
            }
            
            return cell;
        }
    }
    else if (indexPath.section==1) {
        if (indexPath.row == 0) {
            // incoming calls
            UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"basic"];
            [settingsPresenter setCommonCellStyle:cell];
            
            cell.textLabel.text = NSLocalizedString(@"Common Settings", @"Common Settings");
            
            return cell;
        }
        else if (indexPath.row == 1) {
            // Video quality
            UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"basic"];
            [settingsPresenter setCommonCellStyle:cell];
            
            cell.textLabel.text = NSLocalizedString(@"Video quality", @"Video quality");
            
            return cell;
        }
    }
    else if (indexPath.section == 2) {
        // About
        UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"basic"];
        [settingsPresenter setCommonCellStyle:cell];
        
        cell.textLabel.text = NSLocalizedString(@"About", @"About");
        
        return cell;
    }else if (indexPath.section== 3 && isDebug) {
        if (indexPath.row == 0) {
            UITableViewCell *cell =  [tableView dequeueReusableCellWithIdentifier:@"basic"];
            [settingsPresenter setCommonCellStyle:cell];
            
            cell.textLabel.text = @"Audio codec" ;
            return  cell;
        }
    }
    else if (indexPath.section == 4 && [SettingsManager.sharedSettingsManager useTestPushEnvironment]) {

        EditableDetailTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:@"editable"];
        [settingsPresenter setDetailCellStyle:cell];
        cell.labelTitle.text = @"Push notification url";
        cell.textFieldDetail.text = [SettingsManager.sharedSettingsManager pushNotificationUrl];
        
        return cell;
        
    }
    // will never reach
    return nil;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    ////////////////////////////////////////////////////////////
    // Set cell edges MUST be called here and not in
    // cellForRowAtIndexpath or it won't work on some devices
    ////////////////////////////////////////////////////////////
    [settingsPresenter setCellEdges:cell forTableView:tableView andIndexPath:indexPath];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString: @"https://cloudpbx.rt.ru/login"]];
        }
        else if (indexPath.row == 1) {
            [self performSegueWithIdentifier:@"Account" sender:self];
        }
    }
    else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            [self performSegueWithIdentifier:@"incomingCalls" sender:self];
        }
        else if (indexPath.row == 1) {
            [self performSegueWithIdentifier:@"videoQuality" sender:self];
        }
        else {
            [self performSegueWithIdentifier:@"advanced" sender:self];
        }
    }
    else if (indexPath.section == 2) {
        [self performSegueWithIdentifier:@"about" sender:self];
    }
    else if (indexPath.section == 3 && isDebug) {
        UINavigationController *navigation = self.navigationController;
        CodecVC *codecVC = [self.storyboard instantiateViewControllerWithIdentifier:@"CodecVC"];
        [navigation showViewController:codecVC sender:self];
    }
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (SettingsManager.sharedSettingsManager.useTestPushEnvironment) {
        if (textField != nil && [textField.text isEqualToString: @""]) {
            [SettingsManager.sharedSettingsManager saveParameter:kUseTestPushEnvironment withValue:textField.text];
        }
    }
}

@end
