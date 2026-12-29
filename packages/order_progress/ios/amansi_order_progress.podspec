Pod::Spec.new do |s|
  s.name = 'amansi_order_progress'
  s.version = '0.0.1'
  s.summary = 'Naddina order tracking on the lock screen.'
  s.homepage = 'https://naddinaexpress.com'
  s.license = { :type => 'Proprietary' }
  s.author = 'Naddina'
  s.source = { :path => '.' }
  s.source_files = 'amansi_order_progress/Sources/amansi_order_progress/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'
  s.swift_version = '5.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
