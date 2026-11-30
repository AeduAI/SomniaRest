#!/usr/bin/env python3
"""Dependency-free, deterministic Xcode project generator."""
import hashlib, pathlib, plistlib
root = pathlib.Path(__file__).resolve().parents[1]
objects = {}
def uid(key): return hashlib.sha1(key.encode()).hexdigest()[:24].upper()
def add(key, body): objects[uid(key)] = body; return uid(key)
def arr(items): return '(' + ', '.join(items) + ',)' if items else '()'
def q(value): return '"' + str(value).replace('"', '\\"') + '"'
targets = ['SomniaREST', 'RestMonitor', 'RestShield', 'RestShieldAction', 'RestWidget']
# Shared sources per target: the Screen Time extensions never draw SwiftUI, and
# the widget never touches Screen Time, so neither links what it does not use.
shared = {'SomniaREST': ['Models', 'Protection', 'Theme', 'ThemeArt', 'IconData'], 'RestMonitor': ['Models', 'Protection'],
          'RestShield': ['Models', 'Protection'], 'RestShieldAction': ['Models', 'Protection'], 'RestWidget': ['Models', 'Theme', 'ThemeArt']}
# The shared String Catalog (English source, Simplified Chinese) goes into every
# target that shows text; a target's own *.xcstrings (InfoPlist) is added too.
localized = ['SomniaREST', 'RestShield', 'RestWidget']
# Alternate app icons, one per theme besides the primary Warm Dusk set.
alternate_icons = ['AppIcon-Moonlit', 'AppIcon-Lavender', 'AppIcon-Paper']
products = []
refs = []
for target in targets:
    extension = target != 'SomniaREST'
    # English is the development language: a device in any language the app
    # does not offer falls back to it, never to Simplified Chinese.
    info = {'CFBundleDevelopmentRegion': 'en', 'CFBundleDisplayName': 'Somnia REST' if not extension or target == 'RestWidget' else target, 'CFBundleIdentifier': '$(PRODUCT_BUNDLE_IDENTIFIER)', 'CFBundleExecutable': '$(EXECUTABLE_NAME)', 'CFBundleName': '$(PRODUCT_NAME)', 'CFBundlePackageType': 'XPC!' if extension else 'APPL', 'CFBundleShortVersionString': '0.1.0', 'CFBundleVersion': '1'}
    if extension:
        point = {'RestMonitor': 'com.apple.deviceactivity.monitor-extension', 'RestShield': 'com.apple.ManagedSettingsUI.shield-configuration-service', 'RestShieldAction': 'com.apple.ManagedSettings.shield-action-service', 'RestWidget': 'com.apple.widgetkit-extension'}[target]
        # WidgetKit finds the @main WidgetBundle itself; it takes no principal class.
        info['NSExtension'] = {'NSExtensionPointIdentifier': point} if target == 'RestWidget' else {'NSExtensionPointIdentifier': point, 'NSExtensionPrincipalClass': '$(PRODUCT_MODULE_NAME).' + target}
    else:
        info.update({'LSRequiresIPhoneOS': True, 'UILaunchScreen': {}, 'UISupportedInterfaceOrientations': ['UIInterfaceOrientationPortrait'], 'UIApplicationSceneManifest': {'UIApplicationSupportsMultipleScenes': False}, 'NSCalendarsFullAccessUsageDescription': 'Somnia uses the start time of tomorrow’s first event in the one calendar you choose to calculate tonight’s plan. Event titles and details are not saved.', 'CFBundleURLTypes': [{'CFBundleURLName': 'com.somnia.rest', 'CFBundleURLSchemes': ['somniarest']}]})
    (root/target/'Info.plist').write_bytes(plistlib.dumps(info))
    entitlements = {'com.apple.security.application-groups': ['group.com.somnia.rest']}
    if target != 'RestWidget': entitlements['com.apple.developer.family-controls'] = True
    (root/target/(target+'.entitlements')).write_bytes(plistlib.dumps(entitlements))
    files = sorted((root/target).glob('*.swift')) + [root/'Shared'/(name+'.swift') for name in shared[target]]
    builds = []
    for file in files:
        path = str(file.relative_to(root))
        ref = add('file:'+path, f'isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {q(path)}; sourceTree = "<group>";')
        if ref not in refs: refs.append(ref)
        builds.append(add(target+':'+path, f'isa = PBXBuildFile; fileRef = {ref};'))
    sources = add(target+':sources', f'isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = {arr(builds)}; runOnlyForDeploymentPostprocessing = 0;')
    frameworks = add(target+':frameworks', 'isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0;')
    resources = []
    catalogs = sorted((root/target).glob('*.xcassets')) + sorted((root/target).glob('*.xcstrings'))
    if target in localized: catalogs.append(root/'Shared'/'Localizable.xcstrings')
    for catalog in catalogs:
        path = str(catalog.relative_to(root))
        kind = 'folder.assetcatalog' if catalog.suffix == '.xcassets' else 'text.json.xcstrings'
        ref = add('file:'+path, f'isa = PBXFileReference; lastKnownFileType = {kind}; path = {q(path)}; sourceTree = "<group>";')
        if ref not in refs: refs.append(ref)
        resources.append(add(target+':'+path, f'isa = PBXBuildFile; fileRef = {ref};'))
    suffix = 'appex' if extension else 'app'
    product = add(target+':product', f'isa = PBXFileReference; explicitFileType = {"wrapper.app-extension" if extension else "wrapper.application"}; path = {target}.{suffix}; sourceTree = BUILT_PRODUCTS_DIR;')
    products.append(product)
    configs = []
    for config in ['Debug','Release']:
        settings = {'PRODUCT_NAME': '$(TARGET_NAME)', 'PRODUCT_BUNDLE_IDENTIFIER': 'com.somnia.rest' + ('.'+target if extension else ''), 'INFOPLIST_FILE': target+'/Info.plist', 'CODE_SIGN_ENTITLEMENTS': target+'/'+target+'.entitlements', 'CODE_SIGN_STYLE': 'Automatic', 'SWIFT_VERSION': '5.0', 'IPHONEOS_DEPLOYMENT_TARGET': '17.0', 'TARGETED_DEVICE_FAMILY': '1', 'SDKROOT': 'iphoneos', 'SUPPORTED_PLATFORMS': 'iphoneos iphonesimulator', 'SWIFT_EMIT_LOC_STRINGS': 'YES', 'GENERATE_INFOPLIST_FILE': 'NO', 'LD_RUNPATH_SEARCH_PATHS': '$(inherited) @executable_path/Frameworks' + (' @executable_path/../../Frameworks' if extension else ''), 'SWIFT_OPTIMIZATION_LEVEL': '-Onone' if config == 'Debug' else '-O', 'SWIFT_ACTIVE_COMPILATION_CONDITIONS': 'DEBUG' if config == 'Debug' else '', 'DEBUG_INFORMATION_FORMAT': 'dwarf', 'ENABLE_USER_SCRIPT_SANDBOXING': 'YES'}
        if extension: settings.update({'APPLICATION_EXTENSION_API_ONLY': 'YES','SKIP_INSTALL': 'YES'})
        else: settings.update({'ASSETCATALOG_COMPILER_APPICON_NAME': 'AppIcon', 'ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES': ' '.join(alternate_icons)})
        configs.append(add(target+':'+config, 'isa = XCBuildConfiguration; buildSettings = {' + ''.join(k+' = '+q(v)+';' for k,v in settings.items()) + '}; name = '+config+';'))
    configlist = add(target+':configs', f'isa = XCConfigurationList; buildConfigurations = {arr(configs)}; defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;')
    phases = [sources, frameworks]
    if resources: phases.append(add(target+':resources', f'isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = {arr(resources)}; runOnlyForDeploymentPostprocessing = 0;'))
    deps = []
    if not extension:
        embedded = []
        for ext in targets[1:]:
            embedded.append(add('embed:'+ext, f'isa = PBXBuildFile; fileRef = {uid(ext+":product")}; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy,);}};'))
            proxy = add('proxy:'+ext, f'isa = PBXContainerItemProxy; containerPortal = {uid("project")}; proxyType = 1; remoteGlobalIDString = {uid(ext+":target")}; remoteInfo = {ext};')
            deps.append(add('dependency:'+ext, f'isa = PBXTargetDependency; target = {uid(ext+":target")}; targetProxy = {proxy};'))
        phases.append(add('embed', f'isa = PBXCopyFilesBuildPhase; buildActionMask = 2147483647; dstPath = ""; dstSubfolderSpec = 13; files = {arr(embedded)}; name = "Embed App Extensions"; runOnlyForDeploymentPostprocessing = 0;'))
    add(target+':target', f'isa = PBXNativeTarget; buildConfigurationList = {configlist}; buildPhases = {arr(phases)}; buildRules = (); dependencies = {arr(deps)}; name = {target}; productName = {target}; productReference = {product}; productType = "com.apple.product-type.{"app-extension" if extension else "application"}";')
productgroup = add('products', f'isa = PBXGroup; children = {arr(products)}; name = Products; sourceTree = "<group>";')
main = add('main', f'isa = PBXGroup; children = {arr(refs+[productgroup])}; sourceTree = "<group>";')
configs = [add('project:'+c, f'isa = XCBuildConfiguration; buildSettings = {{CLANG_ENABLE_MODULES = YES;}}; name = {c};') for c in ['Debug','Release']]
configlist = add('project:configs', f'isa = XCConfigurationList; buildConfigurations = {arr(configs)}; defaultConfigurationIsVisible = 0; defaultConfigurationName = Release;')
add('project', f'isa = PBXProject; attributes = {{LastUpgradeCheck = 2600;}}; buildConfigurationList = {configlist}; compatibilityVersion = "Xcode 14.0"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base, "zh-Hans",); mainGroup = {main}; productRefGroup = {productgroup}; projectDirPath = ""; projectRoot = ""; targets = {arr([uid(t+":target") for t in targets])};')
project = root/'SomniaREST.xcodeproj'
project.mkdir(exist_ok=True)
(project/'project.pbxproj').write_text('// !$*UTF8*$!\n{archiveVersion = 1; classes = {}; objectVersion = 56; objects = {\n'+'\n'.join(k+' = {'+v+'};' for k,v in objects.items())+'\n}; rootObject = '+uid('project')+'; }\n')
schemes = project/'xcshareddata/xcschemes'; schemes.mkdir(parents=True,exist_ok=True)
reference = f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{uid("SomniaREST:target")}" BuildableName="SomniaREST.app" BlueprintName="SomniaREST" ReferencedContainer="container:SomniaREST.xcodeproj"/>'
(schemes/'SomniaREST.xcscheme').write_text(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2600" version="1.3"><BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{reference}</BuildActionEntry></BuildActionEntries></BuildAction><TestAction buildConfiguration="Debug"/><LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" allowLocationSimulation="YES"><BuildableProductRunnable runnableDebuggingMode="0">{reference}</BuildableProductRunnable></LaunchAction><ProfileAction buildConfiguration="Release"><BuildableProductRunnable runnableDebuggingMode="0">{reference}</BuildableProductRunnable></ProfileAction><AnalyzeAction buildConfiguration="Debug"/><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/></Scheme>''')
print(project)
