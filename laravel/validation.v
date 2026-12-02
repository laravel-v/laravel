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
			if r == 'required' {
				if (out[field] or { '' }) == '' {
					return error('validation: ${field} is required')
				}
			}
			if r.starts_with('max:') {
				limit := r.all_after(':').int()
				if (out[field] or { '' }).len > limit {
					return error('validation: ${field} exceeds max length')
				}
			}
		}
	}
	return out
}
