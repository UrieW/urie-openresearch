extends Control

const PAYPAL_URL := "https://paypal.com"
const BASE_GAME_APP_ID := 480        # Replace with your Base Game Steam App ID
const SUPPORTER_DLC_APP_ID := 480    # Replace with your Supporter DLC's Steam App ID
const TIP_PRODUCT_ID := "tip_tier_1" # Must match your Google Play Console ID

@onready var donate_button: Button = $donbtn
@onready var thank_you_label: Label = $ThankYouLabel

var billing_client: Object = null
var steam_api: Object = null

func _ready() -> void:
	thank_you_label.visible = false

	if OS.has_feature("steam") and ClassDB.class_exists("Steam"):
		steam_api = ClassDB.instantiate("Steam") if not Engine.has_singleton("Steam") else Engine.get_singleton("Steam")
		if not steam_api.isSteamRunning():
			steam_api.steamInitEx(BASE_GAME_APP_ID, true)
		
		steam_api.dlc_installed.connect(_on_steam_dlc_installed)
		if steam_api.isDlcInstalled(SUPPORTER_DLC_APP_ID):
			_show_thank_you_ui(true)

	elif OS.get_name() == "Android" and Engine.has_singleton("GodotPlayBilling"):
		billing_client = Engine.get_singleton("GodotPlayBilling")
		billing_client.purchase_updated.connect(_on_android_purchase_updated)
		billing_client.startConnection()

func _process(_delta: float) -> void:
	if steam_api != null:
		steam_api.run_callbacks()

func _on_donate_button_pressed() -> void:
	if OS.has_feature("steam"):
		_trigger_steam_dlc()
	elif OS.has_feature("pc") or OS.has_feature("web"):
		# Covers standalone Windows, macOS, Linux, BSD, and Web builds
		OS.shell_open(PAYPAL_URL)
	elif OS.get_name() == "Android":
		_trigger_android_tip()

func _trigger_steam_dlc() -> void:
	if steam_api == null:
		return
	if steam_api.isOverlayEnabled():
		steam_api.activateGameOverlayToStore(SUPPORTER_DLC_APP_ID, 0)
	#else:
	#	OS.shell_open("https://steampowered.com" % SUPPORTER_DLC_APP_ID)

func _on_steam_dlc_installed(app_id: int) -> void:
	if app_id == SUPPORTER_DLC_APP_ID:
		_show_thank_you_ui(true)

func _trigger_android_tip() -> void:
	if billing_client != null and billing_client.isReady():
		billing_client.purchase(TIP_PRODUCT_ID)

func _on_android_purchase_updated(purchases: Array) -> void:
	for purchase in purchases:
		if purchase.sku == TIP_PRODUCT_ID and purchase.purchase_state == 1:
			billing_client.consumePurchase(purchase.purchase_token)
			_show_thank_you_ui(false)

func _show_thank_you_ui(hide_button: bool) -> void:
	thank_you_label.text = "Thank you for supporting the app!"
	thank_you_label.visible = true
	if hide_button:
		donate_button.visible = false
