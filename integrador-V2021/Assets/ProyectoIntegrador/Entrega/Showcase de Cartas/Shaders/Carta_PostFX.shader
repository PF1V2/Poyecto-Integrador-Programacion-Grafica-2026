// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "PI04 Carta/PostFX Cartas"
{
	Properties
	{
		_MainTex ( "Screen", 2D ) = "black" {}
		_DistortSpeed("Distort Speed", Range( 0 , 5)) = 1
		_DistortAmount("Distort Amount", Range( 0 , 0.05)) = 0
		_BloomTex("Bloom Tex", 2D) = "white" {}
		_BloomThreshold("Bloom Threshold", Range( 0 , 2)) = 0.8
		_BloomTint("Bloom Tint", Color) = (1,1,1,1)
		_BloomIntensity("Bloom Intensity", Range( 0 , 3)) = 0
		_VignetteMin("Vignette Min", Range( 0 , 1)) = 0.3
		_VignetteMax("Vignette Max", Range( 0 , 1.5)) = 0.8
		_GrayAmount("Gray Amount", Range( 0 , 1)) = 0
		_VignetteAmount("Vignette Amount", Range( 0 , 1)) = 0
		_VignetteColor("Vignette Color", Color) = (0,0,0,1)
		_DistortDepthMin("Distort Depth Min", Range( 0 , 20)) = 4.5
		_DistortDepthMax("Distort Depth Max", Range( 0 , 20)) = 6

	}

	SubShader
	{
		LOD 0

		
		
		ZTest Always
		Cull Off
		ZWrite Off

		
		Pass
		{ 
			CGPROGRAM 

			

			#pragma vertex vert_img_custom 
			#pragma fragment frag
			#pragma target 3.0
			#include "UnityCG.cginc"
			#include "UnityShaderVariables.cginc"


			struct appdata_img_custom
			{
				float4 vertex : POSITION;
				half2 texcoord : TEXCOORD0;
				
			};

			struct v2f_img_custom
			{
				float4 pos : SV_POSITION;
				half2 uv   : TEXCOORD0;
				half2 stereoUV : TEXCOORD2;
		#if UNITY_UV_STARTS_AT_TOP
				half4 uv2 : TEXCOORD1;
				half4 stereoUV2 : TEXCOORD3;
		#endif
				float4 ase_texcoord4 : TEXCOORD4;
			};

			uniform sampler2D _MainTex;
			uniform half4 _MainTex_TexelSize;
			uniform half4 _MainTex_ST;
			
			uniform float _DistortSpeed;
			uniform float _DistortAmount;
			uniform float _DistortDepthMin;
			uniform float _DistortDepthMax;
			UNITY_DECLARE_DEPTH_TEXTURE( _CameraDepthTexture );
			uniform float4 _CameraDepthTexture_TexelSize;
			uniform sampler2D _BloomTex;
			uniform float _BloomThreshold;
			uniform float4 _BloomTint;
			uniform float _BloomIntensity;
			uniform float _GrayAmount;
			uniform float4 _VignetteColor;
			uniform float _VignetteMin;
			uniform float _VignetteMax;
			uniform float _VignetteAmount;
			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}
			


			v2f_img_custom vert_img_custom ( appdata_img_custom v  )
			{
				v2f_img_custom o;
				float4 ase_clipPos = UnityObjectToClipPos(v.vertex);
				float4 screenPos = ComputeScreenPos(ase_clipPos);
				o.ase_texcoord4 = screenPos;
				
				o.pos = UnityObjectToClipPos( v.vertex );
				o.uv = float4( v.texcoord.xy, 1, 1 );

				#if UNITY_UV_STARTS_AT_TOP
					o.uv2 = float4( v.texcoord.xy, 1, 1 );
					o.stereoUV2 = UnityStereoScreenSpaceUVAdjust ( o.uv2, _MainTex_ST );

					if ( _MainTex_TexelSize.y < 0.0 )
						o.uv.y = 1.0 - o.uv.y;
				#endif
				o.stereoUV = UnityStereoScreenSpaceUVAdjust ( o.uv, _MainTex_ST );
				return o;
			}

			half4 frag ( v2f_img_custom i ) : SV_Target
			{
				#ifdef UNITY_UV_STARTS_AT_TOP
					half2 uv = i.uv2;
					half2 stereoUV = i.stereoUV2;
				#else
					half2 uv = i.uv;
					half2 stereoUV = i.stereoUV;
				#endif	
				
				half4 finalColor;

				// ase common template code
				float2 texCoord1 = i.uv.xy * float2( 1,1 ) + float2( 0,0 );
				float mulTime3 = _Time.y * _DistortSpeed;
				float2 panner4 = ( mulTime3 * float2( 0.3,0.6 ) + texCoord1);
				float simplePerlin2D5 = snoise( panner4*12.0 );
				simplePerlin2D5 = simplePerlin2D5*0.5 + 0.5;
				float4 screenPos = i.ase_texcoord4;
				float4 ase_screenPosNorm = screenPos / screenPos.w;
				ase_screenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_screenPosNorm.z : ase_screenPosNorm.z * 0.5 + 0.5;
				float eyeDepth63 = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE( _CameraDepthTexture, ase_screenPosNorm.xy ));
				float smoothstepResult66 = smoothstep( _DistortDepthMin , _DistortDepthMax , eyeDepth63);
				float2 ScreenUV10 = ( texCoord1 + ( ( ( simplePerlin2D5 - 0.5 ) * _DistortAmount ) * smoothstepResult66 ) );
				float4 temp_cast_0 = (_BloomThreshold).xxxx;
				float3 desaturateInitialColor25 = ( tex2D( _MainTex, ScreenUV10 ) + ( ( saturate( ( tex2D( _BloomTex, ScreenUV10 ) - temp_cast_0 ) ) * _BloomTint ) * _BloomIntensity ) ).rgb;
				float desaturateDot25 = dot( desaturateInitialColor25, float3( 0.299, 0.587, 0.114 ));
				float3 desaturateVar25 = lerp( desaturateInitialColor25, desaturateDot25.xxx, _GrayAmount );
				float2 texCoord26 = i.uv.xy * float2( 1,1 ) + float2( 0,0 );
				float smoothstepResult32 = smoothstep( _VignetteMin , _VignetteMax , length( ( texCoord26 - float2( 0.5,0.5 ) ) ));
				float4 lerpResult36 = lerp( float4( desaturateVar25 , 0.0 ) , _VignetteColor , ( smoothstepResult32 * _VignetteAmount ));
				

				finalColor = lerpResult36;

				return finalColor;
			} 
			ENDCG 
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
484;73;1469;750;3527.621;705.8353;3.74202;False;False
Node;AmplifyShaderEditor.CommentaryNode;67;-1290.343,-887;Inherit;False;1780;798.2595;Distorsion (Trampa) - Panner + Noise - solo el fondo;15;1;2;3;4;5;6;7;8;9;10;45;64;63;65;66;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;2;-1250.343,-284.6071;Inherit;False;Property;_DistortSpeed;Distort Speed;0;0;Create;True;0;0;0;False;0;False;1;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;1;-1250.343,-484.607;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleTimeNode;3;-973.1338,-248.7405;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.PannerNode;4;-795.212,-378.9748;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0.3,0.6;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;5;-572.3432,-374.607;Inherit;False;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;12;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;65;-852.731,-591.1909;Inherit;False;Property;_DistortDepthMax;Distort Depth Max;12;0;Create;True;0;0;0;False;0;False;6;0;0;20;0;1;FLOAT;0
Node;AmplifyShaderEditor.ScreenDepthNode;63;-803.8369,-817;Inherit;False;0;True;1;0;FLOAT4;0,0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;64;-840.1582,-695.3818;Inherit;False;Property;_DistortDepthMin;Distort Depth Min;11;0;Create;True;0;0;0;False;0;False;4.5;0;0;20;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;7;-441.2986,-252.3936;Inherit;False;Property;_DistortAmount;Distort Amount;1;0;Create;True;0;0;0;False;0;False;0;0;0;0.05;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;6;-358.343,-379.607;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;66;-533.8369,-737;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;8;-150.3432,-384.607;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;45;-173.8365,-637;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;9;66.65683,-489.607;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;10;249.657,-434.607;Inherit;False;ScreenUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.CommentaryNode;68;-1953.758,10.22296;Inherit;False;1480;829.9998;Pantalla + Bloom (Hada y Mago);13;11;12;13;14;15;16;17;18;19;20;21;22;23;;1,1,1,1;0;0
Node;AmplifyShaderEditor.GetLocalVarNode;15;-1913.758,480.2228;Inherit;False;10;ScreenUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SamplerNode;14;-1713.758,424.2228;Inherit;True;Property;_BloomTex;Bloom Tex;2;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;16;-1663.758,680.2228;Inherit;False;Property;_BloomThreshold;Bloom Threshold;3;0;Create;True;0;0;0;False;0;False;0.8;0;0;2;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;17;-1413.758,480.2228;Inherit;False;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.CommentaryNode;70;-433.4522,676.7557;Inherit;False;1360.225;861.3543;Vineta (Monstruo y Hada);11;26;27;28;29;30;31;32;33;34;35;36;;1,1,1,1;0;0
Node;AmplifyShaderEditor.ColorNode;19;-1263.758,630.2228;Inherit;False;Property;_BloomTint;Bloom Tint;4;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SaturateNode;18;-1263.758,480.2228;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.Vector2Node;27;-393.4522,1267.71;Inherit;False;Constant;_Vector0;Vector 0;1;0;Create;True;0;0;0;False;0;False;0.5,0.5;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.TextureCoordinatesNode;26;-393.4522,1067.71;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;13;-1913.758,230.223;Inherit;False;10;ScreenUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TemplateShaderPropertyNode;11;-1913.758,80.22296;Inherit;False;0;0;_MainTex;Shader;False;0;5;SAMPLER2D;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;21;-1063.758,680.2228;Inherit;False;Property;_BloomIntensity;Bloom Intensity;5;0;Create;True;0;0;0;False;0;False;0;0;0;3;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;20;-1063.758,530.2228;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;28;-143.4522,1117.71;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.LengthOpNode;29;56.54773,1117.71;Inherit;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;12;-1663.758,80.22296;Inherit;True;Property;_TextureSample0;Texture Sample 0;0;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;22;-863.7578,580.2228;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;30;-78.65228,1222.208;Inherit;False;Property;_VignetteMin;Vignette Min;6;0;Create;True;0;0;0;False;0;False;0.3;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;31;-57.85225,1344.309;Inherit;False;Property;_VignetteMax;Vignette Max;7;0;Create;True;0;0;0;False;0;False;0.8;0;0;1.5;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;69;-158.5988,125.3503;Inherit;False;530;380;Grayscale (Trampa) - Desaturate;2;24;25;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;24;-149.4975,336.3503;Inherit;False;Property;_GrayAmount;Gray Amount;8;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;23;-713.7578,180.223;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;33;183.7478,1378.11;Inherit;False;Property;_VignetteAmount;Vignette Amount;9;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;32;256.5479,1167.71;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;34;456.5477,1217.71;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;35;261.5472,808.7083;Inherit;False;Property;_VignetteColor;Vignette Color;10;0;Create;True;0;0;0;False;0;False;0,0,0,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.DesaturateOpNode;25;131.4012,195.3503;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.LerpOp;36;686.7726,746.7557;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;0;1190.542,767.9421;Float;False;True;-1;2;ASEMaterialInspector;0;2;PI04 Carta/PostFX Cartas;c71b220b631b6344493ea3cf87110c93;True;SubShader 0 Pass 0;0;0;SubShader 0 Pass 0;1;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;True;7;False;-1;False;True;0;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;0;;0;0;Standard;0;0;1;True;False;;False;0
WireConnection;3;0;2;0
WireConnection;4;0;1;0
WireConnection;4;1;3;0
WireConnection;5;0;4;0
WireConnection;6;0;5;0
WireConnection;66;0;63;0
WireConnection;66;1;64;0
WireConnection;66;2;65;0
WireConnection;8;0;6;0
WireConnection;8;1;7;0
WireConnection;45;0;8;0
WireConnection;45;1;66;0
WireConnection;9;0;1;0
WireConnection;9;1;45;0
WireConnection;10;0;9;0
WireConnection;14;1;15;0
WireConnection;17;0;14;0
WireConnection;17;1;16;0
WireConnection;18;0;17;0
WireConnection;20;0;18;0
WireConnection;20;1;19;0
WireConnection;28;0;26;0
WireConnection;28;1;27;0
WireConnection;29;0;28;0
WireConnection;12;0;11;0
WireConnection;12;1;13;0
WireConnection;22;0;20;0
WireConnection;22;1;21;0
WireConnection;23;0;12;0
WireConnection;23;1;22;0
WireConnection;32;0;29;0
WireConnection;32;1;30;0
WireConnection;32;2;31;0
WireConnection;34;0;32;0
WireConnection;34;1;33;0
WireConnection;25;0;23;0
WireConnection;25;1;24;0
WireConnection;36;0;25;0
WireConnection;36;1;35;0
WireConnection;36;2;34;0
WireConnection;0;0;36;0
ASEEND*/
//CHKSM=BC7FD3DBF46546529847271BC5A8302A4131FCBD