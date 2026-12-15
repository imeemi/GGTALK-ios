//
//  OrayTalkLoginUtility.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/11/20.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "OrayTalkLoginUtility.h"
#import "RootViewController.h"
#import "LeftMenuViewController.h"
#import <OMCSFramework/OMCSFramework.h>
#import "ChatFormControllerManager.h"
#import <sys/utsname.h>
#import <XGPush.h>

@interface OrayTalkLoginUtility()<XGPushTokenManagerDelegate>
{
    LogonUsersList* userLogonList;
    RapidPassiveEngine* _socketEngine;
    RapidPassiveEngine* _socketEngineForRegister;
    TalkBaseInfoTypes* _talkBaseInfoTypes;
    ResourceCenter* _resourceCenter;
}
@end

@implementation OrayTalkLoginUtility
@synthesize portOMCS;
@synthesize portRapidEngine;
@synthesize complexHandler;
@synthesize contactsOutterDelegateArray;
@synthesize controllerManager;
@synthesize customizeHandleDelegateArray;
@synthesize eventChatFormBridge;
@synthesize eventChatListBridge;
@synthesize fileOutterDelegateArray;
@synthesize fileTransDelegateForReceive;
@synthesize fileTransDelegateForSend;
@synthesize notify;
@synthesize rapidEngineDelegateArray;
@synthesize basicOutterDelegateArray;
@synthesize talkBaseHelper;
@synthesize resourceCenter = _resourceCenter;
@synthesize talkBaseInfoTypes = _talkBaseInfoTypes;
static const NSString* KeyForAddressRapidEngine = @"Address of Rapid Engine";
static const NSString* KeyForPortRapidEngine = @"Port of Rapid Engine";
static const NSString* KeyForPortOMCS = @"Port of OMCS";
+(OrayTalkLoginUtility*)sharedInstance
{
    static OrayTalkLoginUtility* instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc]init];
    });
    
    return instance;
}

-(ClientGlobalCache*)clientClobalCache {
    return _resourceCenter.clientGlobalCache;
}

-(void)closeConnectionForESOMCS {
    [self.socketEngine closeConnection];
    [MultimediaManager.multimediaManager closeConnection];
    [XGPush.defaultManager stopXGNotification];
}

-(void)closeConnectionForOMCS {
    [MultimediaManager.multimediaManager closeConnection];
    [XGPush.defaultManager stopXGNotification];
}



-(id<IOrayTalkOrgItem>)getStartOrgInViewWithUser:(id<IOrayTalkUser>)user fromArray:(NSArray<IOrayTalkOrgItem> *)orgList
{
    id<IOrayTalkOrgItem> userOrgItem = nil;
    
    for (id<IOrayTalkOrgItem> item in orgList) {
    
        if([item.orgId isEqualToString:user.orgId])
        {
            userOrgItem = item;
            break;
        }
    }
    
    if(userOrgItem == nil)
    {
        return nil;
        /*
        NSException* ex = [[NSException alloc]initWithName:@"User Error" reason:[NSString stringWithFormat:@"The Org target user belonged is not exist ! UserID：%@, OrgID：%@。",user.ID, user.orgID] userInfo:nil];
        @throw ex;*/
    }
    
    id<IOrayTalkOrgItem> startOrgItem = userOrgItem;
    if(FunctionOptions.orgStartLevelInView > userOrgItem.orgLevel)
    {
        startOrgItem = userOrgItem;
    }
    else
    {
        NSArray* orgIDs = [userOrgItem.orgFullPath componentsSeparatedByString:FunctionOptions.orgPathSeparator];
        NSString * orgID = [orgIDs objectAtIndex:FunctionOptions.orgStartLevelInView];
        for (id<IOrayTalkOrgItem> item in orgList) {
            if([item.orgId isEqualToString:orgID])
            {
                startOrgItem = item;
                break;
            }
        }
    }
    
    return startOrgItem;
}
-(CGSize)screenBound {
    return CGSizeMake(UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height);
}
+(void)executeToUpdateUI:(void (^)())updateUIBlock {
    if (strcmp(dispatch_queue_get_label(DISPATCH_CURRENT_QUEUE_LABEL), dispatch_queue_get_label(dispatch_get_main_queue())) == 0) {
        updateUIBlock();
    }
    else {
        dispatch_async(dispatch_get_main_queue(), ^{
            updateUIBlock();
        });
    }
}
-(AppleDeviceModelType)deviceModelType
{
    static dispatch_once_t onceToken;
    static AppleDeviceModelType modelType;
    dispatch_once(&onceToken, ^{
#if TARGET_IPHONE_SIMULATOR
        // 获取模拟器所对应的 device model
        NSString *platform = NSProcessInfo.processInfo.environment[@"SIMULATOR_MODEL_IDENTIFIER"];
#else
        struct utsname systemInfo;
        uname(&systemInfo);
        NSString *platform = [NSString stringWithCString:systemInfo.machine
                                                encoding:NSUTF8StringEncoding];
#endif
        //simulator
        if ([platform isEqualToString:@"i386"])              modelType = AppleDeviceModelTypeSimulator;
        else if ([platform isEqualToString:@"x86_64"])        modelType = AppleDeviceModelTypeSimulator;
        
        //AirPods
        else if ([platform isEqualToString:@"AirPods1,1"])    modelType = AppleDeviceModelTypeAirPods;
        
        
        
        //iPad mini
        else if ([platform isEqualToString:@"iPad2,5"])    modelType = AppleDeviceModelTypeIPadMini;
        else if ([platform isEqualToString:@"iPad2,6"])    modelType = AppleDeviceModelTypeIPadMini;
        else if ([platform isEqualToString:@"iPad2,7"])    modelType = AppleDeviceModelTypeIPadMini;
        else if ([platform isEqualToString:@"iPad4,4"])    modelType = AppleDeviceModelTypeIPadMini2;
        else if ([platform isEqualToString:@"iPad4,5"])    modelType = AppleDeviceModelTypeIPadMini2;
        else if ([platform isEqualToString:@"iPad4,6"])    modelType = AppleDeviceModelTypeIPadMini2;
        else if ([platform isEqualToString:@"iPad4,7"])    modelType = AppleDeviceModelTypeIPadMini3;
        else if ([platform isEqualToString:@"iPad4,8"])    modelType = AppleDeviceModelTypeIPadMini3;
        else if ([platform isEqualToString:@"iPad4,9"])    modelType = AppleDeviceModelTypeIPadMini3;
        else if ([platform isEqualToString:@"iPad5,1"])    modelType = AppleDeviceModelTypeIPadMini4;
        else if ([platform isEqualToString:@"iPad5,2"])    modelType = AppleDeviceModelTypeIPadMini4;
        
        //iPhone
        else if ([platform isEqualToString:@"iPhone4,1"])     modelType = AppleDeviceModelTypeIPhone4S;
        else if ([platform isEqualToString:@"iPhone5,1"])     modelType = AppleDeviceModelTypeIPhone5;
        else if ([platform isEqualToString:@"iPhone5,2"])     modelType = AppleDeviceModelTypeIPhone5;
        else if ([platform isEqualToString:@"iPhone5,3"])     modelType = AppleDeviceModelTypeIPhone5C;
        else if ([platform isEqualToString:@"iPhone5,4"])     modelType = AppleDeviceModelTypeIPhone5C;
        else if ([platform isEqualToString:@"iPhone6,1"])     modelType = AppleDeviceModelTypeIPhone5S;
        else if ([platform isEqualToString:@"iPhone6,2"])     modelType = AppleDeviceModelTypeIPhone5S;
        else if ([platform isEqualToString:@"iPhone7,1"])     modelType = AppleDeviceModelTypeIPhone6Plus;
        else if ([platform isEqualToString:@"iPhone7,2"])     modelType = AppleDeviceModelTypeIPhone6Plus;
        else if ([platform isEqualToString:@"iPhone8,1"])     modelType = AppleDeviceModelTypeIPhone6S;
        else if ([platform isEqualToString:@"iPhone8,2"])     modelType = AppleDeviceModelTypeIPhone6SPlus;
        else if ([platform isEqualToString:@"iPhone8,4"])     modelType = AppleDeviceModelTypeIPhoneSE;
        else if ([platform isEqualToString:@"iPhone9,1"])     modelType = AppleDeviceModelTypeIPhone7;
        else if ([platform isEqualToString:@"iPhone9,3"])     modelType = AppleDeviceModelTypeIPhone7;
        else if ([platform isEqualToString:@"iPhone9,2"])     modelType = AppleDeviceModelTypeIPhone7Plus;
        else if ([platform isEqualToString:@"iPhone9,4"])     modelType = AppleDeviceModelTypeIPhone7Plus;
        else if ([platform isEqualToString:@"iPhone10,1"])    modelType = AppleDeviceModelTypeIPhone8;
        else if ([platform isEqualToString:@"iPhone10,4"])    modelType = AppleDeviceModelTypeIPhone8;
        else if ([platform isEqualToString:@"iPhone10,2"])    modelType = AppleDeviceModelTypeIPhone8Plus;
        else if ([platform isEqualToString:@"iPhone10,5"])    modelType = AppleDeviceModelTypeIPhone8Plus;
        else if ([platform isEqualToString:@"iPhone10,3"])    modelType = AppleDeviceModelTypeIPhoneX;
        else if ([platform isEqualToString:@"iPhone10,6"])    modelType = AppleDeviceModelTypeIPhoneX;
        
        //iPod touch
        else if ([platform isEqualToString:@"iPod1,1"])    modelType = AppleDeviceModelTypeIPodTouch;
        else if ([platform isEqualToString:@"iPod2,1"])    modelType = AppleDeviceModelTypeIPodTouch2ndGeneration;
        else if ([platform isEqualToString:@"iPod3,1"])    modelType = AppleDeviceModelTypeIPodTouch3rdGeneration;
        else if ([platform isEqualToString:@"iPod4,1"])    modelType = AppleDeviceModelTypeIPodTouch4thGeneration;
        else if ([platform isEqualToString:@"iPod5,1"])    modelType = AppleDeviceModelTypeIPodTouch5thGeneration;
        else if ([platform isEqualToString:@"iPod7,1"])    modelType = AppleDeviceModelTypeIPodTouch6thGeneration;
        else modelType = AppleDeviceModelTypeUnkonwnDeviceType;
    });

    return modelType;
}

-(BOOL)isPhoneX
{
    CGFloat height = UIApplication.sharedApplication.statusBarFrame.size.height;
    if (height >= 44.0) {
        return YES;
    }
    return NO;
}


-(LogonUsersList*)logonUserList {
    return UserLocalPersistence.logonUserList;
}

-(RapidPassiveEngine*)socketEngine {
    return _socketEngine;
}

+(instancetype)allocWithZone:(struct _NSZone*)zone{
    static OrayTalkLoginUtility* instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [super allocWithZone:zone];
    });
    
    return instance;
}

-(id)init
{
    if(self = [super init])
    {
        [self initVariables];
    }
    return self;
}

-(void)initVariables
{
    [RapidPassiveEngine setMaxLengthOfUserID:20];
    [MultimediaManager setMaxUserIDLength:20];
    [RapidPassiveEngine setMaxLengthOfMessage:1024 * 1024 * 10];
    MultimediaManager.multimediaManager.blurValueLocalVideo = 0;
    MultimediaManager.multimediaManager.cameraVideoSize = CGSizeMake(639, 479);
    MultimediaManager.multimediaManager.speakerIndex = ESSpeaker;
    MultimediaManager.multimediaManager.audioMessageController.speakerType = ESSpeaker;
    
    _socketEngine = [[RapidPassiveEngine alloc]init];
    
    _talkBaseInfoTypes = [[TalkBaseInfoTypes alloc]init];
    [_talkBaseInfoTypes initializeWithStartKey:1000];
    talkBaseHelper = [[TalkBaseHelper alloc]init];
    notify = [[RecentListViewControllerNotify alloc]init];
    controllerManager = [[ChatFormControllerManager alloc]init];
    
    _resourceCenter = [[ResourceCenter alloc]init];
    
    portRapidEngine = [[[NSBundle mainBundle]objectForInfoDictionaryKey:(NSString*)KeyForPortRapidEngine] intValue];
    portOMCS = [[[NSBundle mainBundle]objectForInfoDictionaryKey:(NSString*)KeyForPortOMCS]intValue];
    contactsOutterDelegateArray = [NSMutableArray new];
    rapidEngineDelegateArray = [NSMutableArray new];
    complexHandler = [[ComplexCustomizeHandler alloc]init];
    customizeHandleDelegateArray = [NSMutableArray new];
    fileOutterDelegateArray = [NSMutableArray new];
    fileTransDelegateForReceive = [NSMutableArray new];
    fileTransDelegateForSend = [NSMutableArray new];
    basicOutterDelegateArray = [NSMutableArray new];
    
    eventChatListBridge = [[Event2ListViewBridge alloc]init];
    eventChatFormBridge = [[Event2ChatFormBridge alloc]init];
    
    
    
    _socketEngineForRegister = [[RapidPassiveEngine alloc]init];
    [customizeHandleDelegateArray addObject:complexHandler];
}

-(RapidPassiveEngine*)socketEngineForRegister{
    return _socketEngineForRegister;
}

-(UINavigationController*)getNavigationViewController
{
    UINavigationController* navigationViewController = [[UINavigationController alloc]initWithRootViewController:[[RootViewController alloc]init]];
    return navigationViewController;
}



- (void)xgPushDidUpsertAccountsByDict:(nonnull NSDictionary *)accountsDict error:(nullable NSError *)error; {
    if (error == nil) {
        NSLog(@"register account successfully");
    }
    else {
        NSLog(@"register account failed");
    }

}

-(void)reigsterUserAccountForNotification {
    
    int retryCount = 0;
    while (true) {
        if (self.xgToken != nil && ![self.xgToken isEqualToString:@""]) {
            
            //XGPushTokenAccountType accountType = 1;
            //NSDictionary* userDicts = @{@(accountType):OrayTalkLoginUtility.sharedInstance.logonUserId};
            XGPushTokenManager.defaultTokenManager.delegate = self;
            
            NSLog(@"register for push notification with user account");
            //[XGPushTokenManager.defaultTokenManager upsertAccountsByDict:@{ @(accountType):OrayTalkLoginUtility.sharedInstance.logonUserId }];
            //设置账号：
            [[XGPushTokenManager defaultTokenManager] updateBindedIdentifiers:@[@{@"account" : OrayTalkLoginUtility.sharedInstance.logonUserId, @"accountType" : @(0)}]
            bindType:XGPushTokenBindTypeAccount];

            break;
        }
        else {
            if (retryCount > 10) {
                break;
            }
            else {
                [NSThread sleepForTimeInterval:1];
            }
        }
        
        retryCount++;
    }
}


-(void)loginToServer:(NSString*)userId password:(NSString*)password serverAddr:(NSString*)serverAddr withRootWindow:(UIWindow*)window withSavedUserList:(nullable LogonUsersList*)loginUserList loginResultCallback:(nullable void (^)(BOOL,  NSString* __nullable))loginCallback
{
    LogonResponse* response = [_socketEngine initializeWithUserID:userId withPassword:password.MD5 toServer:serverAddr toPort:portRapidEngine withCustomizeHanlder:nil];

    if(response && response.logonResult == Succeed)
    {
        MultimediaManager.multimediaManager.speakerIndex = ESSpeaker;
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_HIGH, 0), ^{
            [self reigsterUserAccountForNotification];
            OMCSLogonResponse* omcsRes =  [MultimediaManager.multimediaManager initializeWithUserID:[NSString stringWithFormat:@"%d#%@", IOS, userId] withPassword:@"" withTargetServer:serverAddr withServerPort:portOMCS];
            
            if (omcsRes.logonResult != SucceedForOMCS) {
                NSLog(@"OMCS Login failed");
            }
        });
        self.logonUserId = userId;
        //self.clientClobalCache.originUserLocalPersistence.logonUserList

        if(loginUserList == nil) loginUserList = [LogonUsersList new];
        
        //loginUserList.delegate = self;
        LogonUserInfo* logonUser = [[LogonUserInfo alloc]initWithUserId:userId withPassword:password serverAddress:serverAddr];
        logonUser.autoLogin = YES;
        logonUser.rememberPassword = YES;
        logonUser.serverAddress = serverAddr;
        [loginUserList addLogonUserWithLogonUser:logonUser];
        
        _socketEngine.contactsOutter.contactsOutterDelegates = contactsOutterDelegateArray;
        _socketEngine.rapidEngineDelegates = rapidEngineDelegateArray;
        _socketEngine.customizeHandlers = customizeHandleDelegateArray;
        _socketEngine.basicOutter.basicOutterDelegates = basicOutterDelegateArray;
        _socketEngine.fileOutter.fileOutterDelegates = fileOutterDelegateArray;
        _socketEngine.fileOutter.fileSendingDelegates = fileTransDelegateForSend;
        _socketEngine.fileOutter.fileReceivingDelegates = fileTransDelegateForReceive;
        
        [_resourceCenter initialize:_socketEngine withHelper:talkBaseHelper withTypes:_talkBaseInfoTypes unitInfoProvider:nil chatRecordGetter:nil listViewNotify:notify viewController:controllerManager callback:^{
            [notify initWithOutter:(NSObject<IBridge4Client>*)OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter withTalkBase:_talkBaseInfoTypes withCache:_resourceCenter.clientGlobalCache withResourceCenter:_resourceCenter];
            
            [complexHandler initByHandleArrayWithLoginFlag:YES handles:@[OrayTalkLoginUtility.sharedInstance.resourceCenter.taskBaseHandler]];
            
            __weak OrayTalkLoginUtility* weakSelf = self;
            
            [OrayTalkLoginUtility executeToUpdateUI:^{
                if(loginCallback)
                {
                    loginCallback(YES, nil);
                }
                [weakSelf doInitUIComponents:window];
            }];
           
            NSArray<id<IOrayTalkUser>>* _searchResult = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter findUser:userId];
            if(_searchResult.count != 0)
            {
                for (id<IOrayTalkUser> user in _searchResult) {
                    if (user.ID == userId) {
                        OrayTalkLoginUtility.sharedInstance.resourceCenter.userFunctionState = ((OrayTalkUserEntity *)user).userState;
                    }
                }
            }
        }];
        
    }
    else
    {
        [_socketEngine closeConnection];
        if(loginCallback)
        {
            loginCallback(NO, response.failureCause);
        }
    }
}
-(void)doInitUIComponents:(UIWindow*)window
{
    OrayTalkUITabBarController *tabBarController = [[OrayTalkUITabBarController alloc]init];
    tabBarController.delegate = self.eventChatListBridge;
    
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:tabBarController];
    [controllerManager initWitchResourceCenter:OrayTalkLoginUtility.sharedInstance.resourceCenter navigationController:navigationController];
    
    window.rootViewController = navigationController;

    NSDictionary *attributes=[NSDictionary dictionaryWithObjectsAndKeys:[UIColor whiteColor],NSForegroundColorAttributeName,nil];

    navigationController.navigationBar.titleTextAttributes = attributes;
    UITabBarItem *recentChatTabBar = [[UITabBarItem alloc] initWithTitle:@"会话" image:[[UIImage imageNamed:@"Conver_btn_nor"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] tag:TabItemsOrdersRECENT_CHAT_TAB_INDEX];
    [recentChatTabBar setSelectedImage:[[UIImage imageNamed:@"Conver_btn_pre"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    RecentChatListViewController *chatList = [[RecentChatListViewController alloc]init];
    chatList.tabBarItem = recentChatTabBar;
    
    OrganizationViewController *org = [[OrganizationViewController alloc]init];
    UITabBarItem *orgTabBar = [[UITabBarItem alloc]initWithTitle:@"组织机构" image:[[UIImage imageNamed:@"structure_icon_nor"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]tag:TabItemsOrdersORGANIZATION_TAB_INDEX];
    [orgTabBar setSelectedImage:[[UIImage imageNamed:@"structure_icon_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    org.tabBarItem = orgTabBar;
    
    ContactsListViewController* contactsListViewController = [[ContactsListViewController alloc]init];
    contactsListViewController.notify = notify;
    UITabBarItem *contactsTabBar = [[UITabBarItem alloc]initWithTitle:@"我的好友" image:[[UIImage imageNamed:@"friend_btn_nor"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] tag:TabItemsOrdersMY_FRIENDS_TAB_INDEX];
    [contactsTabBar setSelectedImage:[[UIImage imageNamed:@"friend_btn_pre"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    contactsListViewController.tabBarItem = contactsTabBar;

    GroupListViewController* groupViewController = [[GroupListViewController alloc]init];
    UITabBarItem *groupTabBar = [[UITabBarItem alloc]initWithTitle:@"讨论组" image:[[UIImage imageNamed:@"group_btn_nor"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] tag:TabItemsOrdersMY_GROUP_TAB_INDEX];
    [groupTabBar setSelectedImage:[[UIImage imageNamed:@"group_btn_pre"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    groupViewController.tabBarItem = groupTabBar;

    LeftMenuViewController* settingViewController = [[LeftMenuViewController alloc]init];
    UITabBarItem* settingTabBar = [[UITabBarItem alloc]initWithTitle:@"设置" image:[[UIImage imageNamed:@"my_btn_nor"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] tag:TabItemsOrdersMY_SETTING_TAB_INDEX];
    [settingTabBar setSelectedImage:[[UIImage imageNamed:@"my_btn_pre"] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal]];
    settingViewController.tabBarItem = settingTabBar;

    tabBarController.viewControllers = [NSArray arrayWithObjects:chatList, org, contactsListViewController, groupViewController,settingViewController, nil];

    tabBarController.organizationViewController = org;
    tabBarController.recentChatListViewController = chatList;
    tabBarController.contactsListViewController = contactsListViewController;
    tabBarController.groupListViewController = groupViewController;

    [eventChatListBridge initUsingResource:OrayTalkLoginUtility.sharedInstance.resourceCenter friendUI:contactsListViewController.friendListBox groupUI:groupViewController.groupListBox recentUI:chatList.recentListBox orgUI:org.orgView listViewNotify:notify  tabBarController:tabBarController];
    [eventChatFormBridge initWithResourceCenter:OrayTalkLoginUtility.sharedInstance.resourceCenter];
}
@end
