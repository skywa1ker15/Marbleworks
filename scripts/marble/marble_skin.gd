class_name MarbleSkin
## Maps cosmetic skin ids (see Cosmetics.SKINS) to marble shader parameters.

static func params(id: String) -> Dictionary:
	match id:
		"steel": return {"pattern": 0, "base_color": Color("c3c9d2"), "metallic_amount": 1.0, "roughness_base": 0.14, "clearcoat_amount": 0.0, "rim_amount": 0.1}
		"wood": return {"pattern": 4, "base_color": Color("d9a46c"), "accent_color": Color("8a5530"), "metallic_amount": 0.0, "roughness_base": 0.5, "clearcoat_amount": 0.35, "rim_amount": 0.0}
		"ceramic": return {"pattern": 2, "base_color": Color("fffaf0"), "accent_color": Color("3d6fd0"), "accent2_color": Color("203f94"), "metallic_amount": 0.0, "roughness_base": 0.1, "clearcoat_amount": 1.0, "rim_amount": 0.1}
		"quartz": return {"pattern": 5, "base_color": Color("f4b4c8"), "accent_color": Color("fff0f5"), "metallic_amount": 0.0, "roughness_base": 0.08, "clearcoat_amount": 1.0, "rim_amount": 0.5}
		"brass": return {"pattern": 0, "base_color": Color("cfa34a"), "metallic_amount": 1.0, "roughness_base": 0.24, "clearcoat_amount": 0.2, "rim_amount": 0.1}
		"emerald": return {"pattern": 1, "base_color": Color("1a9a5c"), "accent_color": Color("8dfcc0"), "accent2_color": Color("0a4a30"), "metallic_amount": 0.0, "roughness_base": 0.03, "clearcoat_amount": 1.0, "rim_amount": 0.6}
		"galaxy": return {"pattern": 3, "base_color": Color("2a1c6e"), "accent_color": Color("ffffff"), "accent2_color": Color("b04cd6"), "metallic_amount": 0.0, "roughness_base": 0.05, "clearcoat_amount": 1.0, "glow_amount": 1.0, "rim_amount": 0.7}
		"moonstone": return {"pattern": 5, "base_color": Color("e5ebf8"), "accent_color": Color("a9c4f5"), "metallic_amount": 0.0, "roughness_base": 0.12, "clearcoat_amount": 1.0, "glow_amount": 0.25, "rim_amount": 1.0}
		"gold": return {"pattern": 0, "base_color": Color("ffd041"), "metallic_amount": 1.0, "roughness_base": 0.18, "clearcoat_amount": 0.3, "rim_amount": 0.1}
	return {"pattern": 1, "base_color": Color("8fd8ee"), "accent_color": Color("ffffff"), "accent2_color": Color("3f9ad6"), "metallic_amount": 0.0, "roughness_base": 0.04, "clearcoat_amount": 1.0, "rim_amount": 0.4}

static func make_material(id: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Materials.SH_MARBLE
	var p := params(id)
	for k in p.keys():
		m.set_shader_parameter(k, p[k])
	return m
