extends Node

var global_reading_percentage: float = 0
var current_report: ReportData = null
var game_title: String = "Urie's Open Research"
var game_subtitle: String = "Starring Yululu!"
var full_title: String = game_title + "-" + game_subtitle
var version: float = 0.01
var current_dir: String = "res://reports"
var bgm_volume: int = 10
var sfx_volume: int = 8
var first_time: bool = true
var tried_again: int = 0 
var age: int = 0
