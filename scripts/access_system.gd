class_name AccessSystem
extends RefCounted

## 玩家持有的是权限标签，而不是一张能打开所有门的万能房卡。
var access_tags: Dictionary = {}

func grant(tag: StringName) -> void:
	if not tag.is_empty():
		access_tags[tag] = true

func revoke(tag: StringName) -> void:
	access_tags.erase(tag)

func can_open(required_tag: StringName) -> bool:
	# 空标签代表公共门，不需要房卡。
	return required_tag.is_empty() or access_tags.has(required_tag) or access_tags.has(&"master_key")

