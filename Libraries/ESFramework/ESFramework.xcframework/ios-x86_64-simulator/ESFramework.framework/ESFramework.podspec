
#
# Be sure to run `pod lib lint TestSDK.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'ESFramework'
  s.version          = '1.0.0'
  s.summary          = 'ESFramework is a SDK including features about user, group, file sending etc. base socket communication'

# This description is used to generate tags and improve search results.
#   * Think: What does it do? Why did you write it? What is the focus?
#   * Try to keep it short, snappy and to the point.
#   * Write the description between the DESC delimiters below.
#   * Finally, don't worry about the indent, CocoaPods strips it!

  s.description      = <<-DESC
TODO: Add long description of the pod here.
                       DESC

  s.homepage         = 'https://lawrencezhang.visualstudio.com/DefaultCollection/ESFrameworkWorkspace/_git/ESFrameworkWorkspace'
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'PERSONAL', :file => 'LICENSE' }
  s.author           = { 'Lawrence Zhang' => 'lawrence.zhang@icloud.com' }
  s.source           = { :git => 'https://lawrencezhang.visualstudio.com/DefaultCollection/ESFrameworkWorkspace/_git/ESFrameworkWorkspace', :branch => 'master'}
  s.exclude_files = "ESFramework/**/*.plist"
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'

  s.ios.deployment_target = '8.1'

  s.source_files = 'ESFramework/**/*'
  
  # s.resource_bundles = {
  #   'TestSDK' => ['TestSDK/Assets/*.png']
  # }

  # s.public_header_files = 'Pod/Classes/**/*.h'
  # s.frameworks = 'UIKit', 'MapKit'
  # s.dependency 'AFNetworking', '~> 2.3'
end
