// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "PI04 Carta/UI Barra de Vida"
{
	Properties
	{
		[PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
		_Color ("Tint", Color) = (1,1,1,1)
		
		_StencilComp ("Stencil Comparison", Float) = 8
		_Stencil ("Stencil ID", Float) = 0
		_StencilOp ("Stencil Operation", Float) = 0
		_StencilWriteMask ("Stencil Write Mask", Float) = 255
		_StencilReadMask ("Stencil Read Mask", Float) = 255

		_ColorMask ("Color Mask", Float) = 15

		[Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0
		_StripeSpeed("Stripe Speed", Range( 0 , 3)) = 0.6
		_ColorLow("Color Low", Color) = (0.9,0.15,0.1,1)
		_Fill("Fill", Range( 0 , 1)) = 1
		_Stripes("Stripes", 2D) = "white" {}
		_ColorHigh("Color High", Color) = (0.25,0.95,0.35,1)
		_ShineSpeed("Shine Speed", Range( 0 , 5)) = 0.8
		_ShineFrequency("Shine Frequency", Range( 0 , 10)) = 2
		_ShineSharpness("Shine Sharpness", Range( 1 , 64)) = 24
		_StripeStrength("Stripe Strength", Range( 0 , 1)) = 0.35
		_ShineIntensity("Shine Intensity", Range( 0 , 3)) = 0.8
		_BackColor("Back Color", Color) = (0.06,0.06,0.08,0.75)
		_Alpha("Alpha", Range( 0 , 1)) = 1

	}

	SubShader
	{
		LOD 0

		Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "PreviewType"="Plane" "CanUseSpriteAtlas"="True" }
		
		Stencil
		{
			Ref [_Stencil]
			ReadMask [_StencilReadMask]
			WriteMask [_StencilWriteMask]
			CompFront [_StencilComp]
			PassFront [_StencilOp]
			FailFront Keep
			ZFailFront Keep
			CompBack Always
			PassBack Keep
			FailBack Keep
			ZFailBack Keep
		}


		Cull Off
		Lighting Off
		ZWrite Off
		ZTest [unity_GUIZTestMode]
		Blend SrcAlpha OneMinusSrcAlpha
		ColorMask [_ColorMask]

		
		Pass
		{
			Name "Default"
		CGPROGRAM
			
			#ifndef UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX
			#define UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input)
			#endif
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0

			#include "UnityCG.cginc"
			#include "UnityUI.cginc"

			#pragma multi_compile __ UNITY_UI_CLIP_RECT
			#pragma multi_compile __ UNITY_UI_ALPHACLIP
			
			#include "UnityShaderVariables.cginc"

			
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
				half2 texcoord  : TEXCOORD0;
				float4 worldPosition : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
				
			};
			
			uniform fixed4 _Color;
			uniform fixed4 _TextureSampleAdd;
			uniform float4 _ClipRect;
			uniform sampler2D _MainTex;
			uniform float4 _BackColor;
			uniform float4 _ColorLow;
			uniform float4 _ColorHigh;
			uniform float _Fill;
			uniform sampler2D _Stripes;
			uniform float _StripeSpeed;
			uniform float _StripeStrength;
			uniform float _ShineSpeed;
			uniform float _ShineFrequency;
			uniform float _ShineSharpness;
			uniform float _ShineIntensity;
			uniform float _Alpha;

			
			v2f vert( appdata_t IN  )
			{
				v2f OUT;
				UNITY_SETUP_INSTANCE_ID( IN );
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);
				UNITY_TRANSFER_INSTANCE_ID(IN, OUT);
				OUT.worldPosition = IN.vertex;
				
				
				OUT.worldPosition.xyz +=  float3( 0, 0, 0 ) ;
				OUT.vertex = UnityObjectToClipPos(OUT.worldPosition);

				OUT.texcoord = IN.texcoord;
				
				OUT.color = IN.color * _Color;
				return OUT;
			}

			fixed4 frag(v2f IN  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( IN );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( IN );

				float4 lerpResult6 = lerp( _ColorLow , _ColorHigh , _Fill);
				float mulTime9 = _Time.y * _StripeSpeed;
				float2 texCoord7 = IN.texcoord.xy * float2( 8,1 ) + float2( 0,0 );
				float2 panner10 = ( mulTime9 * float2( -1,0 ) + texCoord7);
				float lerpResult13 = lerp( 1.0 , tex2D( _Stripes, panner10 ).r , _StripeStrength);
				float2 texCoord33 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float mulTime17 = _Time.y * _ShineSpeed;
				float2 texCoord1 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float4 lerpResult29 = lerp( _BackColor , ( ( lerpResult6 * lerpResult13 ) + ( pow( saturate( sin( ( ( ( texCoord33.x + texCoord33.y ) - mulTime17 ) * _ShineFrequency ) ) ) , _ShineSharpness ) * _ShineIntensity ) ) , step( texCoord1.x , _Fill ));
				float4 appendResult31 = (float4(1.0 , 1.0 , 1.0 , _Alpha));
				
				half4 color = ( lerpResult29 * appendResult31 );
				
				#ifdef UNITY_UI_CLIP_RECT
                color.a *= UnityGet2DClipping(IN.worldPosition.xy, _ClipRect);
                #endif
				
				#ifdef UNITY_UI_ALPHACLIP
				clip (color.a - 0.001);
				#endif

				return color;
			}
		ENDCG
		}
	}
	CustomEditor "ASEMaterialInspector"
	
	
}
/*ASEBEGIN
Version=18900
484;73;1469;750;2647.763;705.9004;1;False;False
Node;AmplifyShaderEditor.CommentaryNode;37;-2650,1000;Inherit;False;2250;520;Brillo metalico;13;33;15;16;17;18;19;20;21;22;23;24;25;26;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;16;-2600,1320;Inherit;False;Property;_ShineSpeed;Shine Speed;5;0;Create;True;0;0;0;False;0;False;0.8;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;33;-2600,1080;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;15;-2270,1120;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;17;-2270,1320;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;36;-2650,400;Inherit;False;1950;520;Energia - Panner;8;7;8;9;10;11;12;13;14;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;8;-2600,720;Inherit;False;Property;_StripeSpeed;Stripe Speed;0;0;Create;True;0;0;0;False;0;False;0.6;0;0;3;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;19;-1940,1360;Inherit;False;Property;_ShineFrequency;Shine Frequency;6;0;Create;True;0;0;0;False;0;False;2;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;18;-1940,1200;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;20;-1610,1240;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;7;-2600,480;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;8,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleTimeNode;9;-2270,720;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;35;-2333.763,-146.893;Inherit;False;700;520;Color segun la vida;3;4;5;6;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;34;-2329.357,-595.1721;Inherit;False;700;370;Llenado - Step;3;1;2;3;;1,1,1,1;0;0
Node;AmplifyShaderEditor.PannerNode;10;-1940,520;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;-1,0;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SinOpNode;21;-1380,1240;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;11;-1610,460;Inherit;True;Property;_Stripes;Stripes;3;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;2;-2279.357,-325.172;Inherit;False;Property;_Fill;Fill;2;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;4;-2283.763,-76.89302;Inherit;False;Property;_ColorLow;Color Low;1;0;Create;True;0;0;0;False;0;False;0.9,0.15,0.1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;12;-1610,800;Inherit;False;Property;_StripeStrength;Stripe Strength;8;0;Create;True;0;0;0;False;0;False;0.35;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;22;-1150,1240;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;5;-2283.763,153.107;Inherit;False;Property;_ColorHigh;Color High;4;0;Create;True;0;0;0;False;0;False;0.25,0.95,0.35,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;23;-1251.489,1370.099;Inherit;False;Property;_ShineSharpness;Shine Sharpness;7;0;Create;True;0;0;0;False;0;False;24;0;1;64;0;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;6;-1923.768,53.10698;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.PowerNode;24;-900,1280;Inherit;False;False;2;0;FLOAT;0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;13;-1280,580;Inherit;False;3;0;FLOAT;1;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;25;-927.2288,1423.713;Inherit;False;Property;_ShineIntensity;Shine Intensity;9;0;Create;True;0;0;0;False;0;False;0.8;0;0;3;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;26;-650,1320;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;1;-2279.357,-515.1721;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;38;-366.812,88.27908;Inherit;False;850;900;parte vacia + aparicion;6;27;28;29;30;31;32;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;14;-950,560;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ColorNode;28;-316.812,168.2791;Inherit;False;Property;_BackColor;Back Color;10;0;Create;True;0;0;0;False;0;False;0.06,0.06,0.08,0.75;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleAddOpNode;27;-316.812,608.2788;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.StepOpNode;3;-1920.658,-445.172;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;30;-284.6173,841.0532;Inherit;False;Property;_Alpha;Alpha;11;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;29;3.18837,428.2788;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;31;34.56976,775.8606;Inherit;False;FLOAT4;4;0;FLOAT;1;False;1;FLOAT;1;False;2;FLOAT;1;False;3;FLOAT;0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;32;283.1883,588.2788;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT4;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;0;650.353,559.3115;Float;False;True;-1;2;ASEMaterialInspector;0;4;PI04 Carta/UI Barra de Vida;5056123faa0c79b47ab6ad7e8bf059a4;True;Default;0;0;Default;2;False;True;2;5;False;-1;10;False;-1;0;1;False;-1;0;False;-1;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;-1;False;True;True;True;True;True;0;True;-9;False;False;False;False;False;False;False;True;True;0;True;-5;255;True;-8;255;True;-7;0;True;-4;0;True;-6;1;False;-1;1;False;-1;7;False;-1;1;False;-1;1;False;-1;1;False;-1;False;True;2;False;-1;True;0;True;-11;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;0;;0;0;Standard;0;0;1;True;False;;False;0
WireConnection;15;0;33;1
WireConnection;15;1;33;2
WireConnection;17;0;16;0
WireConnection;18;0;15;0
WireConnection;18;1;17;0
WireConnection;20;0;18;0
WireConnection;20;1;19;0
WireConnection;9;0;8;0
WireConnection;10;0;7;0
WireConnection;10;1;9;0
WireConnection;21;0;20;0
WireConnection;11;1;10;0
WireConnection;22;0;21;0
WireConnection;6;0;4;0
WireConnection;6;1;5;0
WireConnection;6;2;2;0
WireConnection;24;0;22;0
WireConnection;24;1;23;0
WireConnection;13;1;11;1
WireConnection;13;2;12;0
WireConnection;26;0;24;0
WireConnection;26;1;25;0
WireConnection;14;0;6;0
WireConnection;14;1;13;0
WireConnection;27;0;14;0
WireConnection;27;1;26;0
WireConnection;3;0;1;1
WireConnection;3;1;2;0
WireConnection;29;0;28;0
WireConnection;29;1;27;0
WireConnection;29;2;3;0
WireConnection;31;3;30;0
WireConnection;32;0;29;0
WireConnection;32;1;31;0
WireConnection;0;0;32;0
ASEEND*/
//CHKSM=ADD550DC65668931A7B3D264C421D6C9FBCE2508