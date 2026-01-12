//
//  SelectableItemTableViewController.m
//  softphone
//
//  Created by Anton Shavarin on 29/08/2018.
//  Copyright © 2018 Firma «Svetets LTD». All rights reserved.
//

#import "SelectableItemTableViewController.h"

@interface SelectableItemTableViewController () {
    AVAudioPlayer *player;
}

@end

@implementation SelectableItemTableViewController

@synthesize numberOfRows, listOfItems, type, settingsPresenter;
@synthesize passedAccountModel;

NSInteger selectedRow;
NSString* checkedValue;

NSArray<NSNumber*>* bitrateValues;
NSArray<NSString*>* ringtoneValues;

- (void)viewDidLoad {
    [super viewDidLoad];
    settingsPresenter = [[SettingsPresenter alloc] init];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    
    // Remove bottom white lines
    [[TablePresenter sharedPresenter] removeBottomWhiteLine:self.tableView];
    
    bitrateValues = @[@"128 kbps", @"256 kbps", @"384 kbps", @"512 kbps", @"768 kbps", @"1024 kbps"];
    ringtoneValues = @[@"ringtone1", @"ringtone2"];
    
    // passed via segue
    if (type == nil) {
        type = @"default";
        checkedValue = @"";
    }
    else if ([type isEqualToString:@"transport protocol"]) {
        checkedValue = [SettingsManager.sharedSettingsManager AccountSipTransport];
        self.navigationItem.title = NSLocalizedString(@"Transport protocol", @"Transport protocol");
    }
    else if ([type isEqualToString:@"wlan"]) {
        listOfItems = bitrateValues;
        checkedValue = [SettingsManager.sharedSettingsManager VideoBitrateWLAN];
        self.navigationItem.title = NSLocalizedString(@"Bitrate WLAN", @"Bitrate WLAN");
    }
    else if ([type isEqualToString:@"3g"]) {
        listOfItems = bitrateValues;
        checkedValue = [SettingsManager.sharedSettingsManager VideoBitrate3G];
        self.navigationItem.title = NSLocalizedString(@"Bitrate 3G/4G", @"Bitrate 3G/4G");
    }
    else if ([type isEqualToString:@"ringtone"]) {
        listOfItems = ringtoneValues;
        checkedValue = [SettingsManager.sharedSettingsManager IncomingCallsRingtone];
        self.navigationItem.title = NSLocalizedString(@"Ringtone", @"Ringtone");
    }
    
    // passed via segue
    if (listOfItems != nil) {
        numberOfRows = listOfItems.count;
    }
    else {
        numberOfRows = 1;
    }
    
    [self presetStyle];
}

- (void) presetStyle {
    [self.view setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setBackgroundColor:StyleApp.navigationColor];
    [self.tableView setSeparatorColor:StyleApp.navigationColor];
    [[TablePresenter sharedPresenter] presetTableViewConstraints:self.widthTableViewConstraint LeftOffset:self.leftTableViewOffsetConstraint RightOffset:self.rightTableViewOffsetConstraint];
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
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return numberOfRows;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return defaultTableRowHeight;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"checkbox" forIndexPath:indexPath];
    
    // Configure the cell...
    cell.textLabel.text = listOfItems[indexPath.row];
    [cell setBackgroundColor:StyleApp.navigationColor];
    [cell.textLabel setTextColor:StyleApp.defaultTextColor];
    [cell setTintColor:StyleApp.defaultTextColor];
    [settingsPresenter setCommonCellStyle:cell];
    NSString* checkedString;
    
    if ([type isEqualToString:@"wlan"] || [type isEqualToString:@"3g"]) {
        checkedString = [NSString stringWithFormat:@"%@ kbps", checkedValue];
    }
    else {
        checkedString = checkedValue;
    }
    
    if ([checkedString isEqualToString:cell.textLabel.text]) {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
        selectedRow = indexPath.row;
    }
    else {
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath {
    ////////////////////////////////////////////////////////////
    // Set cell edges MUST be called here and not in
    // cellForRowAtIndexpath or it won't work on some devices
    ////////////////////////////////////////////////////////////
    [settingsPresenter setCellEdges:cell forTableView:tableView andIndexPath:indexPath];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (selectedRow != indexPath.row) {
        UITableViewCell* checkedCell = tableView.visibleCells[selectedRow];
        checkedCell.accessoryType = UITableViewCellAccessoryNone;
        
        UITableViewCell* cell = tableView.visibleCells[indexPath.row];
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
        
        selectedRow = indexPath.row;
        
        if ([type isEqualToString:@"wlan"] || [type isEqualToString:@"3g"]) {
            NSString *suffix = @" kbps";
            NSRange needleRange = NSMakeRange(0, cell.textLabel.text.length - suffix.length);
            NSString *needle = [cell.textLabel.text substringWithRange:needleRange];
            checkedValue = needle;
        }
        else {
            if ([type isEqualToString:@"ringtone"]) {
                [self playSound:[NSString stringWithFormat:@"%@%ld", type, ([indexPath row]+1)]];
                // [[AppDelegate shared] setupCallKit];
            }
            checkedValue = cell.textLabel.text;
        }
    }
}

-(void)viewWillDisappear:(BOOL)animated {
    if ([type isEqualToString:@"transport protocol"]) {
        // If was passed by reference here
        if (passedAccountModel != nil) {
            passedAccountModel.sipTransport = checkedValue;
            
            for (UIViewController *controller in self.navigationController.viewControllers) {
                if ([controller isKindOfClass:[AccountTableViewController class]]) {
                    AccountTableViewController *accountVC = (AccountTableViewController *)controller;
                    accountVC.currentAccountModel = passedAccountModel;
                    break;
                }
                else if([controller isKindOfClass:[LoginViewController class]]) {
                    LoginViewController *loginVC = (LoginViewController *)controller;
                    loginVC.accountModel = passedAccountModel;
                    break;
                }
            }
        }
    }
    else if ([type isEqualToString:@"wlan"]) {
        [SettingsManager.sharedSettingsManager saveParameter:kVideoBitrateWLAN withValue:checkedValue];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
    else if ([type isEqualToString:@"3g"]) {
        [SettingsManager.sharedSettingsManager saveParameter:kVideoBitrate3G withValue:checkedValue];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
    else if ([type isEqualToString:@"ringtone"]) {
        [SettingsManager.sharedSettingsManager saveParameter:kIncomingCallsRingtone withValue:checkedValue];
        [SettingsManager.sharedSettingsManager saveSettings];
    }
}

- (void) playSound: (NSString*) soundName {
    NSError * error = nil;
    NSURL * url = [[NSBundle mainBundle] URLForResource: soundName withExtension:@"wav"];
    if( url)
    {
        player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
        [player play];
    }
}

@end
