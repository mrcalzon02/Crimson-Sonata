extends RefCounted
# Two generation slots. Never overwrite the newest valid record.
const FLAGS = ["unlocked","cargo","restored","forged","harvested","shortcut"]
const VERSION=1

static func valid(data)->bool:
	if not data is Dictionary or data.get("version")!=VERSION: return false
	for key in FLAGS:
		if not data.get(key) is bool: return false
	if not data.get("found") is Array or data.found.size()!=3: return false
	for value in data.found:
		if not value is bool: return false
	if not data.get("generation") is float or data.generation<1 or data.generation!=floor(data.generation): return false
	if not data.get("blood") is float or data.blood not in [0.0,1.0]: return false
	if data.blood>0 and not data.harvested: return false
	if (data.cargo or data.restored) and not data.unlocked: return false
	if data.cargo and data.restored: return false
	if data.forged and not data.restored: return false
	for key in ["engineer", "backup", "briefed"]:
		if not data.get(key,false) is bool: return false
	if data.get("engineer",false) and not data.restored: return false
	if data.get("backup",false) and (not data.get("engineer",false) or not data.found.all(func(item): return item)): return false
	if not data.get("ids") is Array: return false
	var points=4 if data.restored else (3 if data.cargo else (2 if data.unlocked else 1))
	if not preload("atlas.gd").new().restore(data.ids,points): return false
	return true

static func read_file(path:String)->Dictionary:
	if not FileAccess.file_exists(path): return {}
	var file=FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()>4096: return {}
	var parser=JSON.new()
	if parser.parse(file.get_as_text())!=OK or not valid(parser.data): return {}
	return parser.data

static func latest(slot:String)->Dictionary:
	if slot.is_empty(): return {}
	var a=read_file(slot+".a")
	var b=read_file(slot+".b")
	return a if a.get("generation",0)>b.get("generation",0) else b

static func write(slot:String, data:Dictionary)->bool:
	if slot.is_empty(): return true
	var gen=int(latest(slot).get("generation",0))+1
	data.generation=gen
	data.version=VERSION
	var path=slot+(".a" if gen%2 else ".b")
	var file=FileAccess.open(path,FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify(data))
	file.close()
	return read_file(path).get("generation",0)==gen
