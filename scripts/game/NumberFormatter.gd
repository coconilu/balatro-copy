extends RefCounted
class_name NumberFormatter


static func format_number(value: float) -> String:
	if abs(value - round(value)) < 0.001:
		return str(int(round(value)))
	return "%.2f" % value
