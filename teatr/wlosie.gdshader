shader_type canvas_item;
render_mode unshaded;

// Atlas barwny jest oryginalnym obrazem. R8 w drugim kanale CanvasTexture
// zawiera wysokości pasm włosia. Próbki tkwią w UV farby, także na siatkach.
uniform vec4 farba_rytu : source_color = vec4(0.);
uniform float widmo = 0.;

void fragment(){
	vec4 c=COLOR;
	if(textureSize(NORMAL_TEXTURE,0).x>2000){
		vec2 px=1./vec2(textureSize(NORMAL_TEXTURE,0));
		float ile=texture(NORMAL_TEXTURE,UV).r-.502;
		float bruzda=texture(NORMAL_TEXTURE,UV+px*vec2(.65,1.08)).r-texture(NORMAL_TEXTURE,UV-px*vec2(.65,1.08)).r;
		float l=dot(c.rgb,vec3(.29,.54,.17));
		float zlam=clamp(.24+l*1.1,.24,1.);
		float swiatlo=ile*.65-bruzda*.47;
		vec3 ochra=vec3(1.,.86,.64);
		vec3 chlod=vec3(.65,.78,1.);
		c.rgb+=zlam*(swiatlo*mix(c.rgb,vec3(l),.23)+ile*mix(chlod,ochra,smoothstep(.22,.62,l))*.068);
		c.rgb+=max(0.,-bruzda-.056)*zlam*ochra*.25;
		c.rgb=mix(vec3(l),c.rgb,1.053);
		c.rgb*=vec3(1.+.105*(l-.34));
		c.a=clamp(c.a*(1.+ile*.21*(1.-c.a)),0.,1.);
	}
	// Laserunek w półtonach. Zachowuje głębokie brązy i łamane biele włosia.
	float ton=dot(c.rgb,vec3(.27,.58,.15));
	if(farba_rytu.a>0.0){
		vec3 barwa=farba_rytu.rgb;
		float v=max(max(barwa.r,barwa.g),barwa.b);
		vec3 olej=mix(barwa*.15,barwa, smoothstep(.015,.66,ton));
		olej=mix(olej,vec3(.99,.967,.92),smoothstep(.59,1.02,ton)*(.4+.47*v));
		olej*=.64+.73*ton;
		float rdzen=max(c.r/(.01+max(c.g,c.b)),c.g/(.01+max(c.r,c.b)));
		float rezerwa=max(smoothstep(1.95,2.7,rdzen),smoothstep(.75,.99,ton));
		c.rgb=mix(c.rgb,olej,farba_rytu.a*(.46+.33*smoothstep(.03,.31,ton))*(1.-.84*rezerwa));
	}
	if(widmo>0.){
		c.rgb=mix(c.rgb,vec3(.67,.81,.9)*(.28+1.12*ton),widmo);
		c.a*=mix(1.,smoothstep(.018,.28,ton),.72*widmo);
	}
	COLOR=c;
}
