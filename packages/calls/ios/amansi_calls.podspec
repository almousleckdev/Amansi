Pod::Spec.new do |s|
  s.name = 'amansi_calls'
  s.version = '0.0.1'
  s.summary = 'Naddina voice calls on iPhone.'
  s.homepage = 'https://naddinaexpress.com'
  s.license = { :type => 'Proprietary' }
  s.author = 'Naddina'
  s.source = { :path => '.' }
  s.source_files = 'amansi_calls/Sources/amansi_calls/**/*.swift'
  s.resource_bundles = { 'amansi_calls_privacy' => ['amansi_calls/Sources/amansi_calls/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
