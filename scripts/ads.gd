extends Node
const BOTTOM_BANNER_CONTEXTS = ["home","map","gate","completion","shop","projects","milestones","settings"]
signal banner_height_changed(pixels: int)
signal banner_insets_changed(top: int, bottom: int)
signal changed
signal result(placement: String, earned: bool)
var rewarded_interstitial: RewardedInterstitialAd
var rewarded_interstitial_loading := false
var interstitial: InterstitialAd
var banner: AdView
var context := ""
var banner_ready := false
var banner_generation := 0
var generation := 0
var full_screen := false
var interstitial_loading := false
var interstitial_count := 0
var eligible_completions := 0
var last_full_screen_ms := 0
var session_start_ms := Time.get_ticks_msec()
var rewarded_on_completion := false
var diagnostics: Array[String] = []
var display_token := 0
var continuation: Callable
var ad: RewardedAd
var pending := ""
var transaction := ""
var initialized := false
var loading := false
var earned := false
func _ready() -> void:
 if OS.get_name()!="Android" or not Engine.has_singleton("PoingGodotAdMobConsentInformation"): return
 UserMessagingPlatform.consent_information.update(ConsentRequestParameters.new(),_consent_updated,func(_error): _initialize_if_allowed())
func _consent_updated() -> void:
 if UserMessagingPlatform.consent_information.get_consent_status()==ConsentInformation.ConsentStatus.REQUIRED:
  UserMessagingPlatform.load_consent_form(func(form): form.show(func(_error): _initialize_if_allowed()),func(_error): _initialize_if_allowed())
 else: _initialize_if_allowed()
func _initialize_if_allowed() -> void:
 changed.emit()
 var status = UserMessagingPlatform.consent_information.get_consent_status()
 if status not in [ConsentInformation.ConsentStatus.OBTAINED,ConsentInformation.ConsentStatus.NOT_REQUIRED]: return
 if initialized: return
 initialized=true
 var listener = OnInitializationCompleteListener.new()
 listener.on_initialization_complete=func(_status):
  _load()
  load_interstitial()
  load_rewarded_interstitial()
  set_context(context)
 MobileAds.initialize(listener)
func privacy_required() -> bool:
 return UserMessagingPlatform.consent_information.get_privacy_options_requirement_status()==ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED
func privacy() -> void:
 UserMessagingPlatform.show_privacy_options_form(func(_error):
  initialized=false
  invalidate()
  _initialize_if_allowed()
 )
func _load() -> void:
 if not initialized or loading or ad!=null: return
 loading=true
 var epoch=generation
 var callback = RewardedAdLoadCallback.new()
 callback.on_ad_loaded=func(value):
  if epoch!=generation:
   value.destroy(); return
  ad=value
  log_status("Rewarded loaded")
  loading=false
  changed.emit()
 callback.on_ad_failed_to_load=func(_error):
  if epoch!=generation: return
  log_status("Rewarded unavailable; retry in 45 seconds")
  Telemetry.event("ad_load_failed")
  loading=false
  changed.emit()
  get_tree().create_timer(45).timeout.connect(_load)
 var ad_unit_id: String = ProjectSettings.get_setting("gameplay/ads/rewarded_android_unit_id","")
 if ad_unit_id.is_empty():
  loading=false; log_status("Rewarded unit is not configured"); return
 RewardedAdLoader.new().load(ad_unit_id,AdRequest.new(),callback)
 changed.emit()
func available() -> bool:
 return ad!=null and pending.is_empty() and not full_screen
func bonus_available() -> bool:
 return rewarded_interstitial!=null and pending.is_empty() and not full_screen and not rewarded_on_completion and Time.get_ticks_msec()-last_full_screen_ms>=60000
func show_reward(placement: String, tx: String) -> bool:
 if not (bonus_available() if placement=="bonus" else available()):
  result.emit(placement,false)
  return false
 full_screen=true
 if context=="completion": rewarded_on_completion=true
 pending=placement
 transaction=tx
 earned=false
 log_status("Rewarded started: "+placement)
 Telemetry.event("ad_start",{"placement":placement})
 display_token+=1
 var token=display_token
 var callbacks = FullScreenContentCallback.new()
 callbacks.on_ad_dismissed_full_screen_content=func():
  if token==display_token and pending==placement: _finish()
 callbacks.on_ad_failed_to_show_full_screen_content=func(_error):
  if token!=display_token or pending!=placement: return
  Telemetry.event("ad_failed",{"placement":pending})
  _finish()
 var active_ad = rewarded_interstitial if placement=="bonus" else ad
 active_ad.full_screen_content_callback=callbacks
 var listener = OnUserEarnedRewardListener.new()
 listener.on_user_earned_reward=func(_item):
  if token!=display_token or earned or pending!=placement or transaction!=tx: return
  earned=true
  if placement in ["double","bonus"]: Progress.grant(tx,100)
  elif placement=="hint":
   if not tx in Progress.data.transactions:
    Progress.data.hint_credits+=1
    Progress.grant(tx,0)
  elif placement=="preview": Progress.grant(tx,0)
  Telemetry.event("ad_reward",{"placement":placement})
 set_context(context)
 active_ad.show(listener)
 changed.emit()
 return true
func _finish() -> void:
 if pending.is_empty(): return
 var placement = pending
 var was_earned = earned
 full_screen=false
 last_full_screen_ms=Time.get_ticks_msec()
 if not earned: Telemetry.event("ad_cancelled",{"placement":placement})
 pending=""
 if placement=="bonus":
  if rewarded_interstitial!=null: rewarded_interstitial.destroy(); rewarded_interstitial=null
 elif ad!=null: ad.destroy(); ad=null
 set_context(context)
 log_status("Rewarded finished: "+str(was_earned))
 result.emit(placement,was_earned)
 changed.emit()
 if placement=="bonus": load_rewarded_interstitial()
 else: _load()

func log_status(message: String) -> void:
 diagnostics.append(message)
 if diagnostics.size()>12: diagnostics.pop_front()
 changed.emit()

func invalidate() -> void:
 generation+=1
 loading=false
 interstitial_loading=false
 rewarded_interstitial_loading=false
 if rewarded_interstitial!=null: rewarded_interstitial.destroy(); rewarded_interstitial=null
 if ad!=null: ad.destroy(); ad=null
 if interstitial!=null: interstitial.destroy(); interstitial=null
 if banner!=null: banner.destroy(); banner=null
 banner_ready=false
 _emit_banner_insets(0)
 if not pending.is_empty(): _finish()
 _end_interstitial()

func _emit_banner_insets(pixels: int) -> void:
 banner_height_changed.emit(pixels)
 banner_insets_changed.emit(pixels if context=="puzzle" else 0,pixels if context!="puzzle" else 0)

func banner_visible_here() -> bool:
 return context=="puzzle" or context in BOTTOM_BANNER_CONTEXTS

func set_context(value: String) -> void:
 if value=="completion" and context!="completion": rewarded_on_completion=false
 context=value
 if banner==null: _emit_banner_insets(0)
 if banner!=null:
  if banner_visible_here() and not full_screen and banner_ready:
   banner.set_position(AdPosition.TOP if context=="puzzle" else AdPosition.BOTTOM)
   banner.show()
   _emit_banner_insets(maxi(0,banner.get_height_in_pixels()))
  else:
   banner.hide(); _emit_banner_insets(0)
 elif banner_visible_here() and initialized:
  load_banner()

func resize_banner() -> void:
 banner_generation+=1
 if banner!=null: banner.destroy(); banner=null
 banner_ready=false
 set_context(context)

func load_banner() -> void:
 if not initialized or banner!=null: return
 var epoch=generation
 banner_generation+=1
 var banner_epoch=banner_generation
 banner=AdView.new(ProjectSettings.get_setting("gameplay/ads/banner_android_unit_id"),AdSize.get_current_orientation_anchored_adaptive_banner_ad_size(AdSize.FULL_WIDTH),AdPosition.TOP if context=="puzzle" else AdPosition.BOTTOM)
 banner.hide()
 banner.ad_listener.on_ad_loaded=func():
  if epoch!=generation or banner_epoch!=banner_generation: return
  banner_ready=true
  log_status("Banner loaded")
  set_context(context)
 banner.ad_listener.on_ad_failed_to_load=func(_error):
  if epoch!=generation or banner_epoch!=banner_generation: return
  banner.destroy(); banner=null; banner_ready=false
  _emit_banner_insets(0)
  log_status("Banner unavailable; retry in 45 seconds")
  get_tree().create_timer(45).timeout.connect(func():
   if epoch==generation: set_context(context))
 banner.load_ad(AdRequest.new())

func load_interstitial() -> void:
 if not initialized or interstitial_loading or interstitial!=null: return
 interstitial_loading=true
 var epoch=generation
 var callback=InterstitialAdLoadCallback.new()
 callback.on_ad_loaded=func(value):
  if epoch!=generation: value.destroy(); return
  interstitial=value; interstitial_loading=false
  log_status("Interstitial loaded")
 callback.on_ad_failed_to_load=func(_error):
  if epoch!=generation: return
  interstitial_loading=false
  log_status("Interstitial unavailable; retry in 45 seconds")
  get_tree().create_timer(45).timeout.connect(func():
   if epoch==generation: load_interstitial())
 InterstitialAdLoader.new().load(ProjectSettings.get_setting("gameplay/ads/interstitial_android_unit_id"),AdRequest.new(),callback)

func interstitial_eligible() -> bool:
 return eligible_completions>=3 and interstitial_count<3 and Time.get_ticks_msec()-maxi(session_start_ms,last_full_screen_ms)>=180000 and not rewarded_on_completion and not full_screen

func next_repair(first_completion: bool, level_id: int, next: Callable) -> void:
 if full_screen: return
 if first_completion and level_id>5: eligible_completions+=1
 if not first_completion or level_id<=5 or not interstitial_eligible() or interstitial==null:
  next.call(); return
 show_interstitial(next)

func show_interstitial(next: Callable) -> void:
 if full_screen: return
 if interstitial==null: next.call(); return
 full_screen=true; continuation=next
 set_context(context)
 var callbacks=FullScreenContentCallback.new()
 display_token+=1
 var token=display_token
 callbacks.on_ad_dismissed_full_screen_content=func():
  if token==display_token and continuation.is_valid(): _end_interstitial()
 callbacks.on_ad_failed_to_show_full_screen_content=func(_error):
  if token==display_token and continuation.is_valid(): _end_interstitial()
 callbacks.on_ad_showed_full_screen_content=func():
  if token==display_token and continuation.is_valid(): interstitial_count+=1; eligible_completions=0
 interstitial.full_screen_content_callback=callbacks
 interstitial.show()

func _end_interstitial() -> void:
 if not continuation.is_valid(): return
 var next=continuation
 continuation=Callable()
 full_screen=false; last_full_screen_ms=Time.get_ticks_msec()
 if interstitial!=null: interstitial.destroy(); interstitial=null
 next.call()
 load_interstitial()

func _exit_tree() -> void:
 if rewarded_interstitial!=null: rewarded_interstitial.destroy()
 if ad!=null: ad.destroy()
 if interstitial!=null: interstitial.destroy()
 if banner!=null: banner.destroy()

func load_rewarded_interstitial() -> void:
 if not initialized or rewarded_interstitial_loading or rewarded_interstitial!=null: return
 var unit: String=ProjectSettings.get_setting("gameplay/ads/rewarded_interstitial_android_unit_id","")
 if unit.is_empty(): return
 rewarded_interstitial_loading=true
 var epoch=generation
 var callback=RewardedInterstitialAdLoadCallback.new()
 callback.on_ad_loaded=func(value):
  if epoch!=generation: value.destroy(); return
  rewarded_interstitial=value; rewarded_interstitial_loading=false
  log_status("Rewarded interstitial loaded")
 callback.on_ad_failed_to_load=func(_error):
  if epoch!=generation: return
  rewarded_interstitial_loading=false
  log_status("Rewarded interstitial unavailable; retry in 45 seconds")
  get_tree().create_timer(45).timeout.connect(func():
   if epoch==generation: load_rewarded_interstitial())
 RewardedInterstitialAdLoader.new().load(unit,AdRequest.new(),callback)
