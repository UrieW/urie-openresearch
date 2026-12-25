extends Button

@onready var main: Node2D = get_tree().root.get_node("main")
@onready var title: Control = owner

const PAYPAL_URL := "https://paypal.com"
const TIP_PRODUCT_ID := "tip_tier_1" # Must match your Google Play Console ID

@onready var thank_you_label: Label = $"../tylabel"

var billing_client: Object = null

func _ready() -> void:
	title.btn_pressed = false
	thank_you_label.visible = false

	if OS.has_feature("steam"):
		get_parent().visible = false # Hides Panel3 so the menu collapses cleanly
		$"../../Panel2/opbtn".focus_neighbor_bottom = $"../../Panel4/crdbtn".get_path()
		$"../../Panel4/crdbtn".focus_neighbor_bottom = $"../../Panel2/opbtn".get_path()
		return

	if OS.get_name() == "Android" and Engine.has_singleton("GodotPlayBilling"):
		billing_client = Engine.get_singleton("GodotPlayBilling")
		billing_client.purchase_updated.connect(_on_android_purchase_updated)
		billing_client.startConnection()
	
func _trigger_android_tip() -> void:
	if billing_client != null and billing_client.isReady():
		billing_client.purchase(TIP_PRODUCT_ID)

func _on_android_purchase_updated(purchases: Array) -> void:
	for purchase in purchases:
		if purchase.sku == TIP_PRODUCT_ID and purchase.purchase_state == 1:
			billing_client.consumePurchase(purchase.purchase_token)
			_show_thank_you_ui(false)

func _show_thank_you_ui(hide_button: bool) -> void:
	thank_you_label.visible = true
	if hide_button:
		visible = false # Hides donbtn directly

func _on_pressed() -> void:
	if OS.has_feature("pc") or OS.has_feature("web"):
		# Covers standalone Windows, macOS, Linux, BSD, and Web builds
		OS.shell_open(PAYPAL_URL)
	elif OS.get_name() == "Android":
		_trigger_android_tip()
