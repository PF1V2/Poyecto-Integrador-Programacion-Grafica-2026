// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "PI04 Carta/Sprite Circulo Magico"
{
	Properties
	{
		[PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
		_Color ("Tint", Color) = (1,1,1,1)
		[MaterialToggle] PixelSnap ("Pixel snap", Float) = 0
		[PerRendererData] _AlphaTex ("External Alpha", 2D) = "white" {}
		_Runes("Runes", 2D) = "white" {}
		_RotationSpeed("Rotation Speed", Range( -3 , 3)) = 0.6
		_Reveal("Reveal", Range( 0 , 1.2)) = 1.2
		_RunesPositionScale("Runes Position Scale", Vector) = (0,0,1,1)
		[HideInInspector] _texcoord( "", 2D ) = "white" {}

	}

	SubShader
	{
		LOD 0

		Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "PreviewType"="Plane" "CanUseSpriteAtlas"="True" }

		Cull Off
		Lighting Off
		ZWrite Off
		Blend One OneMinusSrcAlpha
		
		
		Pass
		{
		CGPROGRAM
			
			#ifndef UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX
			#define UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input)
			#endif
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0
			#pragma multi_compile _ PIXELSNAP_ON
			#pragma multi_compile _ ETC1_EXTERNAL_ALPHA
			#include "UnityCG.cginc"
			#include "UnityShaderVariables.cginc"
			#define ASE_NEEDS_FRAG_COLOR


			struct appdata_t
			{
				float4 vertex   : POSITION;
				float4 color    : COLOR;
				float2 texcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				
			};

			struct v2f
			{
				float4 vertex   : SV_POSITION;
				fixed4 color    : COLOR;
				float2 texcoord  : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
				
			};
			
			uniform fixed4 _Color;
			uniform float _EnableExternalAlpha;
			uniform sampler2D _MainTex;
			uniform sampler2D _AlphaTex;
			uniform float4 _MainTex_ST;
			uniform sampler2D _Runes;
			uniform float4 _RunesPositionScale;
			uniform float _RotationSpeed;
			uniform float _Reveal;

			
			v2f vert( appdata_t IN  )
			{
				v2f OUT;
				UNITY_SETUP_INSTANCE_ID(IN);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);
				UNITY_TRANSFER_INSTANCE_ID(IN, OUT);
				
				
				IN.vertex.xyz +=  float3(0,0,0) ; 
				OUT.vertex = UnityObjectToClipPos(IN.vertex);
				OUT.texcoord = IN.texcoord;
				OUT.color = IN.color * _Color;
				#ifdef PIXELSNAP_ON
				OUT.vertex = UnityPixelSnap (OUT.vertex);
				#endif

				return OUT;
			}

			fixed4 SampleSpriteTexture (float2 uv)
			{
				fixed4 color = tex2D (_MainTex, uv);

#if ETC1_EXTERNAL_ALPHA
				// get the color from an external texture (usecase: Alpha support for ETC1 on android)
				fixed4 alpha = tex2D (_AlphaTex, uv);
				color.a = lerp (color.a, alpha.r, _EnableExternalAlpha);
#endif //ETC1_EXTERNAL_ALPHA

				return color;
			}
			
			fixed4 frag(v2f IN  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( IN );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( IN );

				float2 uv_MainTex = IN.texcoord.xy * _MainTex_ST.xy + _MainTex_ST.zw;
				float2 texCoord4 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float4 temp_output_57_0_g121 = _RunesPositionScale;
				float2 temp_output_2_0_g121 = (temp_output_57_0_g121).zw;
				float2 temp_cast_0 = (1.0).xx;
				float2 temp_output_13_0_g121 = ( ( ( texCoord4 + (temp_output_57_0_g121).xy ) * temp_output_2_0_g121 ) + -( ( temp_output_2_0_g121 - temp_cast_0 ) * 0.5 ) );
				float mulTime23 = _Time.y * _RotationSpeed;
				float TimeVar197_g121 = mulTime23;
				float cos17_g121 = cos( TimeVar197_g121 );
				float sin17_g121 = sin( TimeVar197_g121 );
				float2 rotator17_g121 = mul( temp_output_13_0_g121 - float2( 0.5,0.5 ) , float2x2( cos17_g121 , -sin17_g121 , sin17_g121 , cos17_g121 )) + float2( 0.5,0.5 );
				float4 tex2DNode97_g121 = tex2D( _Runes, rotator17_g121 );
				float temp_output_115_0_g121 = step( ( (temp_output_13_0_g121).y + -0.5 ) , 0.0 );
				float lerpResult125_g121 = lerp( 1.0 , 1.0 , ( 1.0 - temp_output_115_0_g121 ));
				float2 texCoord11 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float smoothstepResult18 = smoothstep( ( _Reveal - 0.15 ) , _Reveal , ( length( ( texCoord11 - float2( 0.5,0.5 ) ) ) * 2.0 ));
				
				fixed4 c = ( ( saturate( ( tex2D( _MainTex, uv_MainTex ) + (( tex2DNode97_g121 * lerpResult125_g121 * tex2DNode97_g121.a )).a ) ) * IN.color ) * ( 1.0 - smoothstepResult18 ) );
				c.rgb *= c.a;
				return c;
			}
		ENDCG
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
-7;150;2560;1221;1637.401;513.239;1.3;False;False
Node;AmplifyShaderEditor.CommentaryNode;25;-1757.181,92.67323;Inherit;False;1280;930;Runas que giran - UI-Sprite Effect Layer  Rotate;7;6;21;3;5;23;4;22;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;22;-1717.181,862.6731;Inherit;False;Property;_RotationSpeed;Rotation Speed;8;0;Create;True;0;0;0;False;0;False;0.6;0;-3;3;0;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;27;-260.5469,195.9899;Inherit;False;1208.737;519.8311;Aparicion del centro hacia afuera;9;19;18;15;17;14;16;13;12;11;;1,1,1,1;0;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;4;-1717.181,412.6731;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleTimeNode;23;-1467.181,862.6731;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.Vector4Node;5;-1717.181,612.673;Inherit;False;Property;_RunesPositionScale;Runes Position Scale;10;0;Create;True;0;0;0;False;0;False;0,0,1,1;0,0,0,0;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.TexturePropertyNode;3;-1717.181,162.6733;Inherit;True;Property;_Runes;Runes;0;0;Create;True;0;0;0;False;0;False;None;None;False;white;Auto;Texture2D;-1;0;2;SAMPLER2D;0;SAMPLERSTATE;1
Node;AmplifyShaderEditor.CommentaryNode;24;-1312.495,-404.5533;Inherit;False;614.1294;282.5809;Circulo base;2;2;1;;1,1,1,1;0;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;11;-226.5562,257.323;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.Vector2Node;12;-170.9708,460.3289;Inherit;False;Constant;_Vector0;Vector 0;1;0;Create;True;0;0;0;False;0;False;0.5,0.5;0,0;0;3;FLOAT2;0;FLOAT;1;FLOAT;2
Node;AmplifyShaderEditor.FunctionNode;21;-1017.18,262.6732;Inherit;False;UI-Sprite Effect Layer;1;;121;789bf62641c5cfe4ab7126850acc22b8;18,74,2,204,2,191,0,225,1,242,0,237,1,249,0,186,0,177,0,182,0,229,0,92,0,98,1,234,0,126,1,129,1,130,1,31,0;18;192;COLOR;1,1,1,1;False;39;COLOR;1,1,1,1;False;37;SAMPLER2D;;False;218;FLOAT2;0,0;False;239;FLOAT2;0,0;False;181;FLOAT2;0,0;False;75;SAMPLER2D;;False;80;FLOAT;1;False;183;FLOAT2;0,0;False;188;SAMPLER2D;;False;33;SAMPLER2D;;False;248;FLOAT2;0,0;False;233;SAMPLER2D;;False;101;SAMPLER2D;;False;57;FLOAT4;0,0,0,0;False;40;FLOAT;0;False;231;FLOAT;1;False;30;FLOAT;1;False;2;COLOR;0;FLOAT2;172
Node;AmplifyShaderEditor.TemplateShaderPropertyNode;1;-1272.495,-334.5533;Inherit;False;0;0;_MainTex;Shader;False;0;5;SAMPLER2D;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleSubtractOpNode;13;29.0292,310.3277;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;6;-717.1804,262.6732;Inherit;False;False;False;False;True;1;0;COLOR;0,0,0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;2;-1022.495,-334.5533;Inherit;True;Property;_TextureSample0;Texture Sample 0;0;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;26;-370.8937,-436.9491;Inherit;False;530.4237;529.5763;Base + runas - color;4;7;8;9;10;;1,1,1,1;0;0
Node;AmplifyShaderEditor.LengthOpNode;14;179.0295,310.3277;Inherit;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;16;40.52289,502.7554;Inherit;False;Property;_Reveal;Reveal;9;0;Create;True;0;0;0;False;0;False;1.2;0;0;1.2;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;7;-330.8937,-273.1894;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;15;329.0292,310.3277;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;17;351.1399,590.3757;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.15;False;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;8;-203.4285,-306.2404;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.VertexColorNode;9;-227.5752,-99.82652;Inherit;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SmoothstepOpNode;18;479.0285,410.3285;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;10;-14.36827,-350.6551;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.OneMinusNode;19;629.0284,410.3285;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;20;962.0805,-67.52298;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;0;1388.507,45.27747;Float;False;True;-1;2;ASEMaterialInspector;0;6;PI04 Carta/Sprite Circulo Magico;0f8ba0101102bb14ebf021ddadce9b49;True;SubShader 0 Pass 0;0;0;SubShader 0 Pass 0;2;False;True;3;1;False;-1;10;False;-1;0;1;False;-1;0;False;-1;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;False;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;0;;0;0;Standard;0;0;1;True;False;;False;0
WireConnection;23;0;22;0
WireConnection;21;37;3;0
WireConnection;21;239;4;0
WireConnection;21;57;5;0
WireConnection;21;40;23;0
WireConnection;13;0;11;0
WireConnection;13;1;12;0
WireConnection;6;0;21;0
WireConnection;2;0;1;0
WireConnection;14;0;13;0
WireConnection;7;0;2;0
WireConnection;7;1;6;0
WireConnection;15;0;14;0
WireConnection;17;0;16;0
WireConnection;8;0;7;0
WireConnection;18;0;15;0
WireConnection;18;1;17;0
WireConnection;18;2;16;0
WireConnection;10;0;8;0
WireConnection;10;1;9;0
WireConnection;19;0;18;0
WireConnection;20;0;10;0
WireConnection;20;1;19;0
WireConnection;0;0;20;0
ASEEND*/
//CHKSM=FBD056C21A3BA6A421288134ECD0C5539E279FF5