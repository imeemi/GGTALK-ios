//
//  UIFriendListSelectionViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/8/18.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "UnitListSelectionViewController.h"

@interface UnitListSelectionViewController ()<UITableViewDelegate, UITableViewDataSource, UnitSelectTableViewCellDelegate>
{
    UITableView* tableView;
    NSMutableArray<id<IOrayTalkUnit>>* unitList;
    NSMutableArray<id<IOrayTalkUnit>>* selectedUnitList;
    BOOL multipleSelect;
}
@end

@implementation UnitListSelectionViewController

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    [super orayTalkViewWillAppear:animated];
    
    self.navigationController.navigationBar.topItem.title = @"选择联系人";
    //self.tabBarController.navigationController.navigationBarHidden = NO;
    self.tabBarController.navigationItem.hidesBackButton=YES;
   
}

-(id)init
{
    if(self = [super init])
    {
        tableView = [[UITableView alloc]init];
        tableView.dataSource = self;
        tableView.delegate = self;
        unitList = [[NSMutableArray alloc]init];
    }
    return self;
}
-(void)confirmForward:(id)sender
{
    if(multipleSelect)
    {
        multipleSelect = NO;
        [tableView reloadData];
        self.navigationItem.rightBarButtonItem.enabled = YES;
        self.navigationItem.leftBarButtonItem.title = @"关闭";
        self.navigationItem.rightBarButtonItem.title = @"多选";
        tableView.allowsSelection = YES;
    }
    else
    {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [selectedUnitList addObject:[unitList objectAtIndex:indexPath.row]];
    UIAlertController* alertController  = [UIAlertController alertControllerWithTitle:@"询问" message:@"确定转发吗？" preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:^(UIAlertAction * _Nonnull action) {
        
    }];
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        if(self.callback)
        {
            self.callback(selectedUnitList, self.fileModel);
        }
        [self dismissViewControllerAnimated:YES completion:nil];
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:okAction];
    [self presentViewController:alertController animated:YES completion:nil];
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 60;
}
-(void)multipleButtonTouched:(id)sender
{
    if(multipleSelect)
    {
        multipleSelect = NO;
        /*
        [tableView reloadData];
        self.navigationItem.rightBarButtonItem.enabled = YES;
        self.navigationItem.leftBarButtonItem.title = @"关闭";
        self.navigationItem.rightBarButtonItem.title = @"多选";*/
    }
    else
    {
        multipleSelect = YES;
        tableView.allowsSelection = NO;
        [tableView reloadData];
        self.navigationItem.rightBarButtonItem.title = @"确定";
        self.navigationItem.rightBarButtonItem.enabled = NO;
        self.navigationItem.leftBarButtonItem.title = @"取消";
    }
}
-(void)orayTalkViewDidLoad
{
    [super orayTalkViewDidLoad];
    multipleSelect = NO;
    selectedUnitList = [[NSMutableArray alloc]init];
    UIBarButtonItem *leftButton = [[UIBarButtonItem alloc]initWithTitle:@"关闭" style:UIBarButtonItemStylePlain target:self action:@selector(confirmForward:)];
    UIBarButtonItem* rightButton = [[UIBarButtonItem alloc]initWithTitle:@"多选" style:UIBarButtonItemStylePlain target:self action:@selector(multipleButtonTouched:)];
    self.navigationItem.leftBarButtonItem = leftButton;
    self.navigationItem.rightBarButtonItem = rightButton;
    
    for (NSString* friendID in [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getAllFriendList]) {
        
        OrayTalkUserEntity* friend = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:friendID];
        
        if(friend)
        {
            [unitList addObject:friend];
        }
    }

    [self.view addSubview:tableView];
    
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.top.right.bottom.equalTo(self.view);
    }];
    
    [tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return unitList.count;
}

-(void)selectChangedToValue:(BOOL)selectValue withModel:(id<IOrayTalkUnit>)unitModel
{
    if(selectValue && ![selectedUnitList containsObject:unitModel])
    {
        [selectedUnitList addObject:unitModel];
    }
    
    if(!selectValue && [selectedUnitList containsObject:unitModel])
    {
        [selectedUnitList removeObject:unitModel];
    }
    
    if(selectedUnitList.count > 0)
    {
        self.navigationItem.rightBarButtonItem.title = [NSString stringWithFormat:@"确定(%ld)", selectedUnitList.count];
        self.navigationItem.rightBarButtonItem.enabled = YES;
    }
    else
    {
        self.navigationItem.rightBarButtonItem.title = @"确定";
        self.navigationItem.rightBarButtonItem.enabled = NO;
    }
}
-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* identifier = @"UnitListSelectionCell";
    UITableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if(!cell)
    {
        cell = [[UnitSelectTableViewCell alloc]init];
        ((UnitSelectTableViewCell*)cell).delegate = self;
    }
    
    [((UnitSelectTableViewCell*)cell) setModel:[unitList objectAtIndex:indexPath.row] canSelect:multipleSelect];
    return cell;
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
