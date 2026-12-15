//
//  CreateGroupViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/5/17.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "CreateGroupViewController.h"
#import "OrayTalkLoginUtility.h"
@interface CreateGroupViewController ()<UITextViewDelegate, UITableViewDelegate, UITableViewDataSource,
UserInfoCellForGroupDelegate, UICollectionViewDataSource, UISearchBarDelegate>
{
    UILabel *labelForAnnouce;
    UITableView* tableView;
    NSArray* userIdList;
    NSMutableArray<NSString*>* selectedUserIdList;
    UICollectionView* collectionView;
    UIView *operationView;
    BOOL searchMode;
    NSArray<id<IOrayTalkUser>>* searchResult;
    UITextField* txtGroupName;
    UITextField* txtGroupId;
    UITextView* txtAnnouce;
}
@end

@implementation CreateGroupViewController

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]initWithTitle:@"确定" style:UIBarButtonItemStylePlain target:self action:@selector(confirmCreateGroup:)];
}

-(void)confirmCreateGroup:(id)sender
{
    [self.view endEditing:YES];
    if([txtGroupId.text isEqualToString:@""])
    {
        [super showValidationMSG:@"组ID不能为空"];
        return;
    }
    if([txtGroupName.text isEqualToString:@""])
    {
        [super showValidationMSG:@"组名不能为空"];
        return;
    }
    
    if(selectedUserIdList.count == 0)
    {
        [super showValidationMSG:@"至少选择一个用户加入组"];
        return;
    }
    if(![selectedUserIdList containsObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        [selectedUserIdList addObject:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID];
    }
    
    [super showProcessingView];
    NSString* groupIDTmp = txtGroupId.text;
    NSString* groupNameTmp = txtGroupName.text;
    NSString* groupAnnouceTmp = txtAnnouce.text;
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        OrayTalkCreateGroupResult res = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter createGroup:groupIDTmp withName:groupNameTmp withAnnounce:groupAnnouceTmp withMembers:self->selectedUserIdList withIsPrivate:false];
         [super hideProcessingView];
        
        if(res == OrayTalkCreateGroupResultExisted)
        {
            [OrayTalkLoginUtility executeToUpdateUI:^{
                [super showValidationMSG:@"同ID的组已经存在"];
            }];
            
            return;
        }
        
        [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:self->txtGroupId.text];
    });
    
}
- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText
{
    if(![searchText isEqualToString:@""])
    {
        searchResult = [OrayTalkLoginUtility.sharedInstance.resourceCenter searchUser:searchText];
        searchMode = YES;
    }
    else
    {
        searchMode = NO;
    }
    
    [tableView reloadData];
}
-(void)orayTalkViewDidLoad
{
    self.view.backgroundColor = UIColor.whiteColor;
    userIdList = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getAllFriendList];
    tableView.dataSource = self;
    tableView.delegate = self;
    tableView.allowsSelection = NO;
    UIView *footView = [[UIView alloc] init];
    [footView setBackgroundColor:[UIColor clearColor]];
    tableView.tableFooterView = footView;

    selectedUserIdList = [[NSMutableArray alloc]init];
    [tableView reloadData];
    searchMode = NO;
    
    UITapGestureRecognizer *tableViewGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tableViewTouchInSide)];
    
    tableViewGesture.cancelsTouchesInView = NO;//是否取消点击处的其他action
    [tableView addGestureRecognizer:tableViewGesture];
}
- (void)tableViewTouchInSide{
    // ------结束编辑，隐藏键盘
    [self.view endEditing:YES];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(void)initComponents
{
    UIScrollView* scrollView = [[UIScrollView alloc]init];
    [self.view addSubview:scrollView];
    //scrollView.backgroundColor = UIColor.greenColor;
    [scrollView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(self.view);
        maker.left.bottom.right.mas_equalTo(self.view);
    }];
 
    UIView *container = [UIView new];
    [scrollView addSubview:container];
    [container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(scrollView);
        make.width.mas_equalTo(scrollView);
    }];
    //container.backgroundColor = UIColor.redColor;
    txtGroupId = [[UITextField alloc]init];
    txtGroupId.borderStyle = UITextBorderStyleRoundedRect;
    txtGroupId.placeholder = @"组ID";
    [container addSubview:txtGroupId];
    [txtGroupId mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(container.mas_left).offset(10);
        maker.right.mas_equalTo(container.mas_centerX).offset(-10);
        maker.top.mas_equalTo(container.mas_top).offset(10);
        maker.height.mas_equalTo(40);
    }];
    
    txtGroupName = [[UITextField alloc]init];
    txtGroupName.borderStyle = UITextBorderStyleRoundedRect;
    
    txtGroupName.placeholder = @"组名称";
    [container addSubview:txtGroupName];
    [txtGroupName mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(container.mas_centerX).offset(10);
        maker.right.mas_equalTo(container.mas_right).offset(-10);
        maker.top.mas_equalTo(container.mas_top).offset(10);
        maker.height.mas_equalTo(40);
    }];
    
    txtAnnouce = [[UITextView alloc]init];
    txtAnnouce.layer.borderColor = [UIColor colorWithRed:229.0/255 green:229.0/255 blue:229.0/255 alpha:1].CGColor;
    txtAnnouce.layer.borderWidth =1.0;
    txtAnnouce.layer.cornerRadius =5.0;
    txtAnnouce.scrollEnabled = YES;
    txtAnnouce.delegate = self;
    [container addSubview:txtAnnouce];
    [txtAnnouce mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.left.mas_equalTo(container.mas_left).offset(10);
        maker.right.mas_equalTo(container.mas_right).offset(-10);
        maker.top.mas_equalTo(self->txtGroupName.mas_bottom).offset(10);
        maker.height.mas_equalTo(80);
    }];
    
    labelForAnnouce  = [[UILabel alloc]init];
    labelForAnnouce.text = @"组公告";
    [txtAnnouce addSubview:labelForAnnouce];
    labelForAnnouce.textColor = [UIColor colorWithRed:211.0/255 green:211.0/255 blue:215.0/255 alpha:1];
    [labelForAnnouce mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self->txtAnnouce).offset(5);
        maker.top.mas_equalTo(self->txtAnnouce).offset(1);
        maker.height.mas_equalTo(40);
    }];
    
    operationView = [[UIView alloc]init];
    operationView.layer.borderWidth = 1;
    operationView.layer.borderColor = [UIColor colorWithRed:229.0/255 green:229.0/255 blue:229.0/255 alpha:1].CGColor;
    [container addSubview:operationView];
    
    [operationView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(container);
        maker.right.mas_equalTo(container);
        maker.top.mas_equalTo(self->txtAnnouce.mas_bottom).offset(10);
        maker.height.mas_equalTo(45);
    }];
    UICollectionViewFlowLayout *layout = ({
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        // 每个cell的大小
        layout.itemSize                    = CGSizeMake(30, 30);
        // 横向滚动
        layout.scrollDirection             = UICollectionViewScrollDirectionHorizontal;
        // cell间的间距
        layout.minimumLineSpacing          = 5;
        
        //CGFloat margin = (ScreenW - 180) * 0.5;
        //layout.sectionInset                = UIEdgeInsetsMake(0, margin, 0, margin);
        
        layout;
    });
    
    collectionView = ({
        UICollectionView *collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        // 这里千万记得在interface哪里写<UICollectionViewDataSource>！！！
        collectionView.backgroundColor = UIColor.whiteColor;
        collectionView.dataSource        = self;
        [collectionView setShowsHorizontalScrollIndicator:NO];
        
        [operationView addSubview:collectionView];
        
        collectionView;
    });
    
    [collectionView mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self->operationView.mas_left);
        maker.top.mas_equalTo(self->operationView.mas_top);
        maker.bottom.mas_equalTo(self->operationView.mas_bottom);
        maker.right.mas_equalTo(self->operationView.mas_left);
    }];
    
    [collectionView registerClass:[SelectedUserCollectionViewCell class] forCellWithReuseIdentifier:@"collectionViewIdentifierForGroup"];
    [collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"MyCollectionViewHeaderView"];
    [collectionView registerClass:[UICollectionReusableView class] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"MyCollectionViewFooterView"];
    
    UISearchBar* searchBar = [[UISearchBar alloc]init];
    searchBar.barTintColor = UIColor.whiteColor;
    searchBar.delegate = self;
    [searchBar  setBackgroundImage:[UIImage new]];
    [searchBar  setLeftPlaceholder: @"用户账号或姓名"];
    
    [operationView addSubview:searchBar];
    [searchBar mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self->collectionView.mas_right);
        maker.top.mas_equalTo(self->operationView.mas_top).offset(5);
        maker.right.mas_equalTo(self->operationView.mas_right).offset(-5);
        maker.bottom.mas_equalTo(self->operationView.mas_bottom).offset(5);
    }];
    
    tableView = [[UITableView alloc]init];
    [container addSubview:tableView];
    
    
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.mas_equalTo(self->operationView.mas_bottom).offset(10);
        maker.left.right.mas_equalTo(container);
        maker.height.mas_equalTo(500);
    }];
    
    [container mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.bottom.mas_equalTo(self->tableView);
    }];
    
}

-(void)cellToCheckedStatusChanged:(NSString *)userId status:(BOOL)itemCheckStatus
{
    if(itemCheckStatus)
    {
        [selectedUserIdList addObject:userId];
    }
    else
    {
        [selectedUserIdList removeObject:userId];
    }
    [collectionView mas_remakeConstraints:^(MASConstraintMaker *maker)
     {
         maker.left.mas_equalTo(self->operationView.mas_left);
         maker.top.mas_equalTo(self->operationView.mas_top);
         maker.bottom.mas_equalTo(self->operationView.mas_bottom);
         if(self->selectedUserIdList.count * 35 >= [UIScreen mainScreen].bounds.size.width / 2)
         {
             maker.right.mas_equalTo(self->operationView.mas_centerX);
         }
         else
         {
             maker.width.mas_equalTo(self->selectedUserIdList.count * 35);
         }
     }];
    [collectionView layoutIfNeeded];
    
    [collectionView reloadData];
    
    if(selectedUserIdList.count > 0 && collectionView.frame.size.width >= [UIScreen mainScreen].bounds.size.width / 2)
    {
        NSUInteger indexOfLastSection = selectedUserIdList.count - 1;
        
        NSIndexPath *path = [NSIndexPath indexPathForItem:indexOfLastSection
                                                inSection:0];

        [collectionView scrollToItemAtIndexPath:path atScrollPosition:UICollectionViewScrollPositionRight animated:YES];
    }
  
}

-(CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 50;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(searchMode)
        return searchResult.count;
    else
        return userIdList.count;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* identifier = @"searchTableViewCellForGroup";
    
    UserInfoCellForGroup* cell = [UserInfoCellForGroup dequeueFromTableView:tableView identifier:identifier];
    cell.delegate = self;
    cell.showCheckBox = YES;
    id<IOrayTalkUser> user = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:searchResult[indexPath.row].ID];
    if(searchMode)
        [cell setUser:user isSelected:[selectedUserIdList containsObject:searchResult[indexPath.row].ID]];
    else
        [cell setUser:user isSelected:[selectedUserIdList containsObject:userIdList[indexPath.row]]];
    return cell;
}
-(void)textViewDidChange:(UITextView *)textView
{
    if (textView.text.length == 0) {
        
        labelForAnnouce.text = @"组公告";
        
    }else{
        
        labelForAnnouce.text = @"";
        
    }
    

}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return selectedUserIdList.count;
}

// The cell that is returned must be retrieved from a call to -dequeueReusableCellWithReuseIdentifier:forIndexPath:
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* collectionViewIdentifier = @"collectionViewIdentifierForGroup";
    SelectedUserCollectionViewCell* cell = [collectionView dequeueReusableCellWithReuseIdentifier:collectionViewIdentifier forIndexPath:indexPath];
    
    if(!cell)
    {
        cell = [[SelectedUserCollectionViewCell alloc]init];
        
    }
    
    
    NSString*  userId = selectedUserIdList[indexPath.row];
    id<IOrayTalkUser> tmpUser = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:userId];
    
    cell.headImage = [[UIImageView alloc]init];
    cell.headImage.image = [GlobalResourceManager getHeadImageByUnit:tmpUser];
    cell.headImage.layer.cornerRadius = 15;
    cell.headImage.layer.masksToBounds = YES;
    [cell.contentView addSubview:cell.headImage];
    [cell.headImage mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.left.bottom.right.mas_equalTo(cell.contentView);
    }];
    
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
