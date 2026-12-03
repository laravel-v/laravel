module laravel

// Validator performs simple rule-based validation.
pub struct Validator {}

pub fn new_validator() Validator {
	return Validator{}
}

pub fn (v Validator) validate(data map[string]string, rules map[string]string) !map[string]string {
	mut out := data.clone()
	for field, rule in rules {
		for r in rule.split('|') {
			rule_name := if r.contains(':') { r.all_before(':') } else { r }
			arg := if r.contains(':') { r.all_after(':') } else { '' }
			if rule_name == 'required' {
				if (out[field] or { '' }) == '' {
					return error('validation: ${field} is required')
				}
			}
			if rule_name == 'min' {
				val := out[field] or { '' }
				if arg.int() > 0 && val.len < arg.int() {
					return error('validation: ${field} is too short')
				}
			}
			if rule_name == 'max' {
				limit := arg.int()
				if (out[field] or { '' }).len > limit {
					return error('validation: ${field} exceeds max length')
				}
			}
			if rule_name == 'email' {
				val := out[field] or { '' }
				if !(val.contains('@') && val.contains('.')) {
					return error('validation: ${field} must be a valid email')
				}
			}
			if rule_name == 'numeric' {
				val := out[field] or { '' }
				mut is_num := val.len > 0
				mut has_digit := false
				for ch in val {
					if ch >= `0` && ch <= `9` {
						has_digit = true
					} else if !(ch == `+` || ch == `-` || ch == `.`) {
						is_num = false
						break
					}
				}
				if !is_num || !has_digit {
					return error('validation: ${field} must be numeric')
				}
			}
			if rule_name == 'in' {
				val := out[field] or { '' }
				mut ok := false
				for option in arg.split(',') {
					if option.trim_space() == val {
						ok = true
						break
					}
				}
				if !ok {
					return error('validation: ${field} is invalid')
				}
			}
		}
	}
	return out
}
