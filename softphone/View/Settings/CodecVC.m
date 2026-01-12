//
//  CodeckVC.m
//  svetophon
//
//  Created by Stas Okunskiy on 04.05.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import "CodecVC.h"
#import <QuartzCore/QuartzCore.h>
#import "AppDelegate.h"
#import "Tools.h"

@interface CodecVC ()

@property (weak, nonatomic) IBOutlet DragAndDropTableView *tableView;
@property (nonatomic,readwrite)NSMutableArray *datasource;
- (IBAction)onDefault:(id)sender;
- (IBAction)onBackBtn:(id)sender;
@property (weak, nonatomic) IBOutlet UIButton *backBtn;

@end

@implementation CodecVC

- (void)viewDidLoad {
    
    [super viewDidLoad];
    // Do any additional setup after loading the view.
   // self.tableView.backgroundColor = [UIColor clearColor];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    self.tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectZero];
    [self.tableView setScrollEnabled:YES];
    
    UIImage *background = [[Tools shared] bagImage:self.view.frame.size];
    [self.view setBackgroundColor:[UIColor colorWithPatternImage:background]];
    
//    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
//    [def setBool:YES forKey:@"isDefaultSetings"];
//    [def synchronize];
    
}

- (void) viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    NSArray *eCodec = [[NSUserDefaults standardUserDefaults] objectForKey:@"EnableCodec"];
    NSArray *dCodec = [[NSUserDefaults standardUserDefaults] objectForKey:@"DisableCodec"];
    NSMutableArray *enabledCodecs = [NSMutableArray new];
    NSMutableArray *disabledCodecs = [NSMutableArray new];
    
    [enabledCodecs addObjectsFromArray:eCodec];
    [disabledCodecs addObjectsFromArray:dCodec];
    [enabledCodecs addObject:@""];
    [disabledCodecs addObject:@""];
    
    _datasource = [NSMutableArray arrayWithObjects:
                   enabledCodecs,
                   disabledCodecs,
                   nil];

    [self.tableView reloadData];
    
}

- (void) viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self onReady];
}

- (void) onReady {
    
    for (NSMutableArray *array in _datasource) {
        for (int i = 0; i<array.count; i++) {
            NSObject *o = [array objectAtIndex:i];
            if ([o isEqual:@""]) {
                [array removeObject:o];
            }
        }
    }
    
    NSMutableArray *enableCodec = _datasource[0];
    NSMutableArray *disableCodec = _datasource[1];
    
    DDLogInfo(@"\n\n array0 : %@ \n array1 : %@",enableCodec,disableCodec);
    int i = 250;
    for (NSString *codec in enableCodec) {
        [Sip.instance setCodecPriority:codec priority:i];
        i--;
    }
    
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    [def setObject:enableCodec forKey:@"EnableCodec"];
    [def setObject:disableCodec forKey:@"DisableCodec"];
    [def setBool:true forKey:@"isDefaultSetings"];
    if ([def synchronize]){
       // [[[AppDelegate shared] voip] setupCodec];
    }
    
    [[[AppDelegate shared] voip] setupCodec];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return _datasource.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return [[_datasource objectAtIndex:section] count];
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *tableViewCellName = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:tableViewCellName];
    if(!cell){
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:tableViewCellName];
    }
    
    cell.textLabel.text = [[_datasource objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    cell.textLabel.textColor = [UIColor whiteColor];
    
    return cell;
}

-(BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSObject *o =[[_datasource objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    if ([o isEqual:@""]) {
        return NO;
    }else{
        return YES;
    }
}

-(void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)destinationIndexPath {
    NSObject *o = [[_datasource objectAtIndex:sourceIndexPath.section] objectAtIndex:sourceIndexPath.row];

    [[_datasource objectAtIndex:sourceIndexPath.section] removeObjectAtIndex:sourceIndexPath.row];
    [[_datasource objectAtIndex:destinationIndexPath.section] insertObject:o atIndex:destinationIndexPath.row];
    
    NSArray *array0 = _datasource[0];
    NSArray *array1 = _datasource[1];

    DDLogInfo(@"\n\n array0 : %@ \n array1 : %@",array0,array1);
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSObject *o =[[_datasource objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    if ([o isEqual:@""]) {
       // [tableView reloadData];
        return;
    }
}


-(void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(UITableViewCellEditingStyleInsert == editingStyle){
        // inserts are always done at the end
        [tableView beginUpdates];
        [_datasource addObject:[NSMutableArray array]];
        [tableView insertSections:[NSIndexSet indexSetWithIndex:[_datasource count]-1] withRowAnimation:UITableViewRowAnimationAutomatic];
        [tableView endUpdates];
        
    }
    else if(UITableViewCellEditingStyleDelete == editingStyle)
    {
        // check if we are going to delete a row or a section
        [tableView beginUpdates];
        if([[_datasource objectAtIndex:indexPath.section] count] == 0)
        {
            [tableView deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationAutomatic];
            [_datasource removeObjectAtIndex:indexPath.section];
        }
        else
        {
            // Delete the row from the table view.
            [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
            // Delete the row from the data source.
            [[_datasource objectAtIndex:indexPath.section] removeObjectAtIndex:indexPath.row];
        }
        [tableView endUpdates];
    }
}

#pragma mark UITableViewDelegate
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 40;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 40;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0:
            return @"Используются";
            break;
        case 1:
            return @"Не используются";
            break;
        default:
            return @"";
            break;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0;
}

#pragma mark -

#pragma mark DragAndDropTableViewDataSource
-(BOOL)canCreateNewSection:(NSInteger)section {
    return NO;
}

#pragma mark -

#pragma mark DragAndDropTableViewDelegate

-(void)tableView:(UITableView *)tableView willBeginDraggingCellAtIndexPath:(NSIndexPath *)indexPath placeholderImageView:(UIImageView *)placeHolderImageView
{
    // this is the place to edit the snapshot of the moving cell
    // add a shadow
    placeHolderImageView.layer.shadowOpacity = .3;
    placeHolderImageView.layer.shadowRadius = 1;
    
    NSObject *o =[[_datasource objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    if ([o isEqual:@""]) {
        [tableView reloadData];
        return;
    }
    
}

-(void)tableView:(DragAndDropTableView *)tableView didEndDraggingCellAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)toIndexPath placeHolderView:(UIImageView *)placeholderImageView
{
    // The cell has been dropped. Remove all empty sections (if you want to)
    NSMutableIndexSet *indexSet = [NSMutableIndexSet indexSet];
    for(int i = 0; i < _datasource.count; i++)
    {
        NSArray *ary = [_datasource objectAtIndex:i];
        if(ary.count == 0)
            [indexSet addIndex:i];
    }
    
    [tableView beginUpdates];
    [tableView deleteSections:indexSet withRowAnimation:UITableViewRowAnimationAutomatic];
    [_datasource removeObjectsAtIndexes:indexSet];
    [tableView endUpdates];
    
}

-(CGFloat)tableView:tableView heightForEmptySection:(NSInteger)section {
    return 0;
}


- (IBAction)onDefault:(id)sender {
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];
    [def setBool:NO forKey:@"isDefaultSetings"];
    [def synchronize];
    if (is_iPad) {
        DDLogDebug(@"...?!!!");
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (IBAction)onBackBtn:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
