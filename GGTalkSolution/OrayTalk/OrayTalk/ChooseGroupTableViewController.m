//
//  ChooseGroupTableViewController.m
//  OrayTalk
//
//  Created by ty on 2019/11/4.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "ChooseGroupTableViewController.h"
#import "OrayTalkLoginUtility.h"
#import "UpdateData4TextViewController.h"
#import "OrayTalkLoginUtility.h"
@interface ChooseGroupTableViewController ()
@property (nonatomic, strong) NSMutableArray<NSString*> *groups;
@property(nonatomic, strong)id<IOrayTalkUser> user;
@end

@implementation ChooseGroupTableViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationItem.title = @"选择分组";
    UIButton*rightButton = [[UIButton alloc]initWithFrame:CGRectMake(0,0,30,30)];
    [rightButton setTitle:@"新增分组" forState:UIControlStateNormal];
    [rightButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    [rightButton addTarget:self action:@selector(addGroup:) forControlEvents:UIControlEventTouchUpInside];
    
    UIBarButtonItem* rightItem = [[UIBarButtonItem alloc]initWithCustomView:rightButton];
    self.navigationItem.rightBarButtonItem = rightItem;
    self.groups = [[NSMutableArray alloc]initWithArray:[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getFriendCatalogList]];
    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
    
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)setUser:(id<IOrayTalkUser>)selectUser
{
    _user = selectUser;
}

-(void)addGroup:(id)sender
{
    UpdateData4TextViewController* vc = [[UpdateData4TextViewController alloc]init];
    vc.updateDataCallback = ^(NSString *updatedText){
        [self.groups addObject:updatedText];
        [self.tableView reloadData];
    };
    [vc setNavigationItemTitle:@"新增分组"];
    [self.navigationController pushViewController:vc animated:YES];
}


#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.groups count];
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *CellTableIndentifier = @"CellTableIdentifier";
    //单元格ID
    //重用单元格
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellTableIndentifier];
    //初始化单元格
    if(cell == nil)
    {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellTableIndentifier];
        //自带有两种基础的tableView样式，UITableViewCellStyleValue1、2. 后面的文章会讲解自定义样式
    }
    
    cell.textLabel.text = [self.groups objectAtIndex:indexPath.row];
//    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

#pragma mark UITableView Delegate
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *groupName = [self.groups objectAtIndex:indexPath.row];
    NSString *oldGroupName = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getFriendCatalogWithFriend:self.user.ID];
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter moveFriendCatalog:self.user.ID from:oldGroupName to:groupName];
    [self.navigationController popViewControllerAnimated:YES];
}


@end
