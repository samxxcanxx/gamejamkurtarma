shader_type canvas_item;

// --- Ayarlar (Inspector'dan değiştirilebilir) ---
uniform vec4 base_color : source_color = vec4(0.1, 0.1, 0.1, 1.0); // Arka plan ana rengi
uniform vec4 pattern_color : source_color = vec4(0.2, 0.2, 0.2, 1.0); // Desen (çizgi) rengi
uniform float pattern_scale : hint_range(1.0, 50.0) = 15.0;            // Desen sıklığı
uniform float pattern_speed : hint_range(-2.0, 2.0) = 0.3;              // Kayma hızı

void fragment() {
	// --- UV Koordinatlarını Hazırla ---
	vec2 uv = UV;

	// --- Zamanla Çapraz Kayma Hesabı ---
	// x ve y koordinatlarını toplayıp zamanla (TIME) çarparak çapraz hareket elde ederiz.
	// pattern_speed ile hız ayarlanır.
	float time_shift = (uv.x + uv.y) * pattern_scale + (TIME * pattern_speed);

	// --- Desen Oluşturma (Sinüs Dalgası) ---
	// 'time_shift' değerinin sinüsünü alarak 0 ile 1 arasında bir desen oluştururuz.
	// 0.5'ten büyükse desen rengi, küçükse ana renk kullanılır.
	// floor() fonksiyonu çizgilerin keskin olmasını sağlar.
	float pattern = floor(sin(time_shift * 2.0)); // Keskin çizgiler
	// Veya daha yumuşak geçiş için: float pattern = sin(time_shift * 2.0) * 0.5 + 0.5;

	// --- Renkleri Birleştirme ---
	// pattern değeri 0.0 ile 1.0 arasında değişir.
	// base_color ve pattern_color renklerini pattern değerine göre karıştırırız.
	vec4 final_color = mix(base_color, pattern_color, pattern);

	COLOR = final_color;
}