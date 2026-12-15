//
//  OrganizationManager.h
//  OrayTalk
//
//  Created by Ping Zhang on 16/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>

#import <ESFrameworkBoots_M/ESFrameworkBoots_M-Swift.h>
#import <ESFrameworkBoots_M/ObjectManager.h>


@protocol OrganizationManagerDelegate;
@protocol IOrayTalkOrgItem;

@interface OrganizationManager<__covariant TOrg : NSObject<IOrayTalkOrgItem>*>  : NSObject
{
    @private
    int _version;
    ObjectManager<NSString*, TOrg>* _itemManager;
}
-(id)initWithOrgList:(NSArray<TOrg> *)list withVersion:(int)ver;
@property(nonatomic, weak)NSObject<OrganizationManagerDelegate>* delegate;
-(NSArray<TOrg> *)getItems;
-(TOrg)getByID:(NSString *)itemID;
-(void)addOrgItem:(TOrg)item;
-(void)updateOrgItem:(TOrg)item;
-(void)deleteOrgItem:(NSString *)item;
-(NSString*)getOrgNameByID:(NSString *)orgID;
-(NSString*)getOrgFullNameByID:(NSString *)orgID;
@property(nonatomic)int version;
@end
