// Made with Amplify Shader Editor
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "PI04 Carta/Card Master"
{
	Properties
	{
		_Cutoff( "Mask Clip Value", Float ) = 0.5
		_MaskFrame("Mask Frame", 2D) = "white" {}
		_MaskLabels("Mask Labels", 2D) = "white" {}
		_CardBase("Card Base", 2D) = "white" {}
		_FoilArea("Foil Area", Range( 0 , 1)) = 0
		_FrameMetallic("Frame Metallic", Range( 0 , 1)) = 0
		_FoilRamp("Foil Ramp", 2D) = "white" {}
		_FoilBands("Foil Bands", Range( 0 , 10)) = 2
		_FrameTint("Frame Tint", Color) = (1,1,1,1)
		_TypeColor("Type Color", Color) = (1,1,1,1)
		_FrameSmoothness("Frame Smoothness", Range( 0 , 1)) = 0.5
		_FoilHueShift("Foil Hue Shift", Range( 0 , 5)) = 1.5
		_FoilTint("Foil Tint", Color) = (1,1,1,1)
		_FoilFresnelBias("Foil Fresnel Bias", Range( 0 , 1)) = 0.3
		_FoilFresnelPower("Foil Fresnel Power", Range( 0 , 10)) = 2
		_FoilPattern("Foil Pattern", 2D) = "white" {}
		_UseRim("Use Rim", Range( 0 , 1)) = 1
		_UseSparkle("Use Sparkle", Range( 0 , 1)) = 1
		_UseFoil("Use Foil", Range( 0 , 1)) = 1
		_UseSweep("Use Sweep", Range( 0 , 1)) = 1
		_SweepSharpness("Sweep Sharpness", Range( 1 , 64)) = 16
		_SweepColor("Sweep Color", Color) = (2,2,2,1)
		_SparkleIntensity("Sparkle Intensity", Range( 0 , 10)) = 2
		_RimColor("Rim Color", Color) = (1,1,1,1)
		_RimIntensity("Rim Intensity", Range( 0 , 5)) = 1
		_RimPower("Rim Power", Range( 0 , 10)) = 3
		_SparkleThreshold("Sparkle Threshold", Range( 0 , 1)) = 0.85
		_SparkleScale("Sparkle Scale", Range( 1 , 300)) = 80
		_SweepFrequency("Sweep Frequency", Range( 0 , 20)) = 3
		_FoilIntensity("Foil Intensity", Range( 0 , 5)) = 1
		_SweepSpeed("Sweep Speed", Range( 0 , 5)) = 0.5
		_LabelHeight("Label Height", 2D) = "white" {}
		_ParallaxScale("Parallax Scale", Range( 0 , 0.1)) = 0.03
		_LabelDepth("Label Depth", Range( 0 , 1)) = 0.6
		[HideInInspector] _texcoord( "", 2D ) = "white" {}
		[HideInInspector] __dirty( "", Int ) = 1
	}

	SubShader
	{
		Tags{ "RenderType" = "TransparentCutout"  "Queue" = "AlphaTest+0" "IsEmissive" = "true"  }
		Cull Back
		CGINCLUDE
		#include "UnityShaderVariables.cginc"
		#include "UnityPBSLighting.cginc"
		#include "Lighting.cginc"
		#pragma target 3.0
		#ifdef UNITY_PASS_SHADOWCASTER
			#undef INTERNAL_DATA
			#undef WorldReflectionVector
			#undef WorldNormalVector
			#define INTERNAL_DATA half3 internalSurfaceTtoW0; half3 internalSurfaceTtoW1; half3 internalSurfaceTtoW2;
			#define WorldReflectionVector(data,normal) reflect (data.worldRefl, half3(dot(data.internalSurfaceTtoW0,normal), dot(data.internalSurfaceTtoW1,normal), dot(data.internalSurfaceTtoW2,normal)))
			#define WorldNormalVector(data,normal) half3(dot(data.internalSurfaceTtoW0,normal), dot(data.internalSurfaceTtoW1,normal), dot(data.internalSurfaceTtoW2,normal))
		#endif
		struct Input
		{
			float2 uv_texcoord;
			float3 viewDir;
			INTERNAL_DATA
			float3 worldPos;
			float3 worldNormal;
		};

		uniform sampler2D _CardBase;
		uniform float4 _CardBase_ST;
		uniform float4 _FrameTint;
		uniform float4 _TypeColor;
		uniform sampler2D _MaskFrame;
		uniform float4 _MaskFrame_ST;
		uniform sampler2D _LabelHeight;
		uniform float _ParallaxScale;
		uniform sampler2D _MaskLabels;
		uniform float4 _MaskLabels_ST;
		uniform float _LabelDepth;
		uniform sampler2D _FoilRamp;
		uniform float _FoilHueShift;
		uniform float _FoilBands;
		uniform float4 _FoilTint;
		uniform float _FoilFresnelBias;
		uniform float _FoilFresnelPower;
		uniform sampler2D _FoilPattern;
		uniform float4 _FoilPattern_ST;
		uniform float _FoilArea;
		uniform float _FoilIntensity;
		uniform float _UseFoil;
		uniform float _SparkleThreshold;
		uniform float _SparkleScale;
		uniform float _SparkleIntensity;
		uniform float _UseSparkle;
		uniform float _SweepSpeed;
		uniform float _SweepFrequency;
		uniform float _SweepSharpness;
		uniform float4 _SweepColor;
		uniform float _UseSweep;
		uniform float _RimIntensity;
		uniform float _RimPower;
		uniform float4 _RimColor;
		uniform float _UseRim;
		uniform float _FrameMetallic;
		uniform float _FrameSmoothness;
		uniform float _Cutoff = 0.5;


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


		void surf( Input i , inout SurfaceOutputStandard o )
		{
			o.Normal = float3(0,0,1);
			float2 uv_CardBase = i.uv_texcoord * _CardBase_ST.xy + _CardBase_ST.zw;
			float4 tex2DNode14 = tex2D( _CardBase, uv_CardBase );
			float2 uv_MaskFrame = i.uv_texcoord * _MaskFrame_ST.xy + _MaskFrame_ST.zw;
			float4 tex2DNode1 = tex2D( _MaskFrame, uv_MaskFrame );
			float FrameMask3 = tex2DNode1.r;
			float4 lerpResult19 = lerp( tex2DNode14 , ( _FrameTint * _TypeColor ) , FrameMask3);
			float scale100 = _ParallaxScale;
			float3 ViewDir98 = i.viewDir;
			float2 Offset104 = ( ( tex2D( _LabelHeight, i.uv_texcoord ).r - 1 ) * ViewDir98.xy * scale100 ) + i.uv_texcoord;
			float2 Offset108 = ( ( tex2D( _LabelHeight, Offset104 ).r - 1 ) * ViewDir98.xy * scale100 ) + Offset104;
			float2 Offset112 = ( ( tex2D( _LabelHeight, Offset108 ).r - 1 ) * ViewDir98.xy * scale100 ) + Offset108;
			float2 Offset116 = ( ( tex2D( _LabelHeight, Offset112 ).r - 1 ) * ViewDir98.xy * scale100 ) + Offset112;
			float2 uv_MaskLabels = i.uv_texcoord * _MaskLabels_ST.xy + _MaskLabels_ST.zw;
			float4 tex2DNode2 = tex2D( _MaskLabels, uv_MaskLabels );
			float LabelMask4 = tex2DNode2.r;
			float lerpResult123 = lerp( 1.0 , tex2D( _LabelHeight, Offset116 ).r , ( LabelMask4 * _LabelDepth ));
			o.Albedo = ( lerpResult19 * lerpResult123 ).rgb;
			float3 ase_worldPos = i.worldPos;
			float3 ase_worldViewDir = normalize( UnityWorldSpaceViewDir( ase_worldPos ) );
			float Diagonal13 = ( i.uv_texcoord.x + i.uv_texcoord.y );
			float2 temp_cast_1 = (( ( ( ase_worldViewDir.x + ase_worldViewDir.y ) * _FoilHueShift ) + ( Diagonal13 * _FoilBands ) )).xx;
			float3 ase_worldNormal = WorldNormalVector( i, float3( 0, 0, 1 ) );
			float fresnelNdotV35 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode35 = ( _FoilFresnelBias + 1.0 * pow( 1.0 - fresnelNdotV35, _FoilFresnelPower ) );
			float2 uv_FoilPattern = i.uv_texcoord * _FoilPattern_ST.xy + _FoilPattern_ST.zw;
			float temp_output_6_0 = saturate( ( tex2DNode1.r + tex2DNode2.r ) );
			float lerpResult9 = lerp( tex2DNode2.r , temp_output_6_0 , _FoilArea);
			float FoilZone10 = lerpResult9;
			float2 appendResult48 = (float2(ase_worldViewDir.x , ase_worldViewDir.y));
			float simplePerlin2D52 = snoise( ( i.uv_texcoord + appendResult48 )*_SparkleScale );
			simplePerlin2D52 = simplePerlin2D52*0.5 + 0.5;
			float mulTime63 = _Time.y * _SweepSpeed;
			float CardMask7 = temp_output_6_0;
			float fresnelNdotV77 = dot( ase_worldNormal, ase_worldViewDir );
			float fresnelNode77 = ( 0.0 + _RimIntensity * pow( 1.0 - fresnelNdotV77, _RimPower ) );
			o.Emission = ( ( ( ( ( ( ( ( tex2D( _FoilRamp, temp_cast_1 ) * _FoilTint ) * fresnelNode35 ) * tex2D( _FoilPattern, uv_FoilPattern ).r ) * FoilZone10 ) * _FoilIntensity ) * _UseFoil ) + ( ( ( step( _SparkleThreshold , simplePerlin2D52 ) * _SparkleIntensity ) * FoilZone10 ) * _UseSparkle ) ) + ( ( ( ( pow( saturate( sin( ( ( Diagonal13 - mulTime63 ) * _SweepFrequency ) ) ) , _SweepSharpness ) * _SweepColor ) * CardMask7 ) * _UseSweep ) + ( ( ( fresnelNode77 * _RimColor ) * CardMask7 ) * _UseRim ) ) ).rgb;
			o.Metallic = ( FrameMask3 * _FrameMetallic );
			o.Smoothness = ( FrameMask3 * _FrameSmoothness );
			o.Alpha = 1;
			clip( tex2DNode14.a - _Cutoff );
		}

		ENDCG
		CGPROGRAM
		#pragma surface surf Standard keepalpha fullforwardshadows 

		ENDCG
		Pass
		{
			Name "ShadowCaster"
			Tags{ "LightMode" = "ShadowCaster" }
			ZWrite On
			CGPROGRAM
			#pragma vertex vert
			#pragma fragment frag
			#pragma target 3.0
			#pragma multi_compile_shadowcaster
			#pragma multi_compile UNITY_PASS_SHADOWCASTER
			#pragma skip_variants FOG_LINEAR FOG_EXP FOG_EXP2
			#include "HLSLSupport.cginc"
			#if ( SHADER_API_D3D11 || SHADER_API_GLCORE || SHADER_API_GLES || SHADER_API_GLES3 || SHADER_API_METAL || SHADER_API_VULKAN )
				#define CAN_SKIP_VPOS
			#endif
			#include "UnityCG.cginc"
			#include "Lighting.cginc"
			#include "UnityPBSLighting.cginc"
			struct v2f
			{
				V2F_SHADOW_CASTER;
				float2 customPack1 : TEXCOORD1;
				float4 tSpace0 : TEXCOORD2;
				float4 tSpace1 : TEXCOORD3;
				float4 tSpace2 : TEXCOORD4;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};
			v2f vert( appdata_full v )
			{
				v2f o;
				UNITY_SETUP_INSTANCE_ID( v );
				UNITY_INITIALIZE_OUTPUT( v2f, o );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );
				UNITY_TRANSFER_INSTANCE_ID( v, o );
				Input customInputData;
				float3 worldPos = mul( unity_ObjectToWorld, v.vertex ).xyz;
				half3 worldNormal = UnityObjectToWorldNormal( v.normal );
				half3 worldTangent = UnityObjectToWorldDir( v.tangent.xyz );
				half tangentSign = v.tangent.w * unity_WorldTransformParams.w;
				half3 worldBinormal = cross( worldNormal, worldTangent ) * tangentSign;
				o.tSpace0 = float4( worldTangent.x, worldBinormal.x, worldNormal.x, worldPos.x );
				o.tSpace1 = float4( worldTangent.y, worldBinormal.y, worldNormal.y, worldPos.y );
				o.tSpace2 = float4( worldTangent.z, worldBinormal.z, worldNormal.z, worldPos.z );
				o.customPack1.xy = customInputData.uv_texcoord;
				o.customPack1.xy = v.texcoord;
				TRANSFER_SHADOW_CASTER_NORMALOFFSET( o )
				return o;
			}
			half4 frag( v2f IN
			#if !defined( CAN_SKIP_VPOS )
			, UNITY_VPOS_TYPE vpos : VPOS
			#endif
			) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( IN );
				Input surfIN;
				UNITY_INITIALIZE_OUTPUT( Input, surfIN );
				surfIN.uv_texcoord = IN.customPack1.xy;
				float3 worldPos = float3( IN.tSpace0.w, IN.tSpace1.w, IN.tSpace2.w );
				half3 worldViewDir = normalize( UnityWorldSpaceViewDir( worldPos ) );
				surfIN.viewDir = IN.tSpace0.xyz * worldViewDir.x + IN.tSpace1.xyz * worldViewDir.y + IN.tSpace2.xyz * worldViewDir.z;
				surfIN.worldPos = worldPos;
				surfIN.worldNormal = float3( IN.tSpace0.z, IN.tSpace1.z, IN.tSpace2.z );
				surfIN.internalSurfaceTtoW0 = IN.tSpace0.xyz;
				surfIN.internalSurfaceTtoW1 = IN.tSpace1.xyz;
				surfIN.internalSurfaceTtoW2 = IN.tSpace2.xyz;
				SurfaceOutputStandard o;
				UNITY_INITIALIZE_OUTPUT( SurfaceOutputStandard, o )
				surf( surfIN, o );
				#if defined( CAN_SKIP_VPOS )
				float2 vpos = IN.pos;
				#endif
				SHADOW_CASTER_FRAGMENT( IN )
			}
			ENDCG
		}
	}
	Fallback "Diffuse"
	CustomEditor "ASEMaterialInspector"
}
/*ASEBEGIN
Version=18900
-7;162;2560;1209;3901.498;2894.648;1;False;False
Node;AmplifyShaderEditor.CommentaryNode;89;-3192.615,-1566.741;Inherit;False;1249.941;981.7866;Mascaras y variables ;13;3;4;7;10;9;8;6;5;2;1;13;12;11;;1,1,1,1;0;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;11;-3044.095,-789.741;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.CommentaryNode;91;-2995.403,-423.259;Inherit;False;2280;915.3344;Foil holografico - Ramp x Fresnel x patron x zona;23;46;44;45;42;43;41;40;38;39;34;35;32;37;36;33;31;27;30;25;26;29;28;24;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleAddOpNode;12;-2736.095,-775.741;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;125;-3484.303,-2719.9;Inherit;False;3831.082;876.6691;Parallax de los labels - Parallax Mapping x4;27;121;120;122;119;118;117;115;123;116;114;113;112;111;108;107;110;109;101;102;105;103;100;99;104;106;98;97;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RangedFloatNode;99;-2933.403,-2653.304;Inherit;False;Property;_ParallaxScale;Parallax Scale;32;0;Create;True;0;0;0;False;0;False;0.03;0;0;0.1;0;1;FLOAT;0
Node;AmplifyShaderEditor.ViewDirInputsCoordNode;97;-3444.303,-2649.9;Inherit;False;Tangent;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.ViewDirInputsCoordNode;24;-2971.403,-374.259;Inherit;False;World;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.CommentaryNode;93;-2940,1330;Inherit;False;2134.889;636.5181;Barrido diagonal - Time a Sin;16;76;75;74;73;72;71;70;68;69;67;66;65;64;61;63;62;;1,1,1,1;0;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;13;-2460.095,-772.741;Inherit;False;Diagonal;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;28;-2705.403,-153.259;Inherit;False;13;Diagonal;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;62;-2920,1512;Inherit;False;Property;_SweepSpeed;Sweep Speed;30;0;Create;True;0;0;0;False;0;False;0.5;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;26;-2828.403,-231.259;Inherit;False;Property;_FoilHueShift;Foil Hue Shift;11;0;Create;True;0;0;0;False;0;False;1.5;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;25;-2705.403,-353.259;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;29;-2810.403,-41.25903;Inherit;False;Property;_FoilBands;Foil Bands;7;0;Create;True;0;0;0;False;0;False;2;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.TexturePropertyNode;101;-3481.714,-2352.557;Inherit;True;Property;_LabelHeight;Label Height;31;0;Create;True;0;0;0;False;0;False;None;None;False;white;Auto;Texture2D;-1;0;2;SAMPLER2D;0;SAMPLERSTATE;1
Node;AmplifyShaderEditor.TextureCoordinatesNode;102;-3345.108,-2480.705;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;98;-3194.303,-2649.9;Inherit;False;ViewDir;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;100;-2636.601,-2658.504;Inherit;False;scale;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;103;-3123.705,-2357.7;Inherit;True;Property;_TextureSample0;Texture Sample 0;32;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleTimeNode;63;-2632,1575;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;92;-2940,580;Inherit;False;1938.147;638.1476;Glitter - ruido + Step segun la vista;14;60;59;58;56;57;54;55;52;53;51;50;49;48;47;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SamplerNode;1;-3115.095,-1496.741;Inherit;True;Property;_MaskFrame;Mask Frame;1;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;27;-2505.403,-353.259;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;106;-2944.303,-1999.899;Inherit;False;98;ViewDir;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SamplerNode;2;-3152.095,-1240.741;Inherit;True;Property;_MaskLabels;Mask Labels;2;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;61;-2810,1412;Inherit;False;13;Diagonal;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;105;-3024.906,-2102.5;Inherit;False;100;scale;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;30;-2505.403,-153.259;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;31;-2305.403,-253.259;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ViewDirInputsCoordNode;47;-2884,846;Inherit;False;World;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleSubtractOpNode;64;-2450,1450;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;5;-2703.095,-1226.741;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ParallaxMappingNode;104;-2724.303,-2499.9;Inherit;False;Normal;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;65;-2595,1671;Inherit;False;Property;_SweepFrequency;Sweep Frequency;28;0;Create;True;0;0;0;False;0;False;3;0;0;20;0;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;6;-2579.095,-1173.741;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;8;-2894.095,-940.741;Inherit;False;Property;_FoilArea;Foil Area;4;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;66;-2250,1500;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;32;-2131.403,-357.259;Inherit;True;Property;_FoilRamp;Foil Ramp;6;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.DynamicAppendNode;48;-2680,845;Inherit;False;FLOAT2;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;36;-2179.403,50.74097;Inherit;False;Property;_FoilFresnelBias;Foil Fresnel Bias;13;0;Create;True;0;0;0;False;0;False;0.3;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;49;-2863,663;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;107;-2410.69,-2351.499;Inherit;True;Property;_TextureSample1;Texture Sample 1;32;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;109;-2380.298,-2099.9;Inherit;False;100;scale;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;110;-2380.298,-1999.899;Inherit;False;98;ViewDir;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RangedFloatNode;37;-2169.403,150.741;Inherit;False;Property;_FoilFresnelPower;Foil Fresnel Power;14;0;Create;True;0;0;0;False;0;False;2;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;33;-2128.403,-143.259;Inherit;False;Property;_FoilTint;Foil Tint;12;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.FresnelNode;35;-1805.404,-53.25903;Inherit;False;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;5;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;9;-2427.095,-1040.741;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;51;-2517,941;Inherit;False;Property;_SparkleScale;Sparkle Scale;27;0;Create;True;0;0;0;False;0;False;80;0;1;300;0;1;FLOAT;0
Node;AmplifyShaderEditor.SinOpNode;67;-2050,1500;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;94;-2151.356,2027.858;Inherit;False;1419.148;467.6296;Rim - Fresnel;9;85;84;83;81;82;80;77;78;79;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;34;-1805.404,-253.259;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ParallaxMappingNode;108;-1980.168,-2502.18;Inherit;False;Normal;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;50;-2450,750;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SamplerNode;39;-1805.404,146.741;Inherit;True;Property;_FoilPattern;Foil Pattern;15;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;38;-1553.104,-153.259;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;53;-2118,681;Inherit;False;Property;_SparkleThreshold;Sparkle Threshold;26;0;Create;True;0;0;0;False;0;False;0.85;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;78;-2027.355,2097.859;Inherit;False;Property;_RimIntensity;Rim Intensity;24;0;Create;True;0;0;0;False;0;False;1;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;114;-1681.794,-2011.3;Inherit;False;98;ViewDir;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;52;-2222,820;Inherit;False;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;111;-1762.252,-2357.802;Inherit;True;Property;_TextureSample2;Texture Sample 2;32;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;10;-2258.095,-953.741;Inherit;False;FoilZone;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;69;-2054,1655;Inherit;False;Property;_SweepSharpness;Sweep Sharpness;20;0;Create;True;0;0;0;False;0;False;16;0;1;64;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;79;-2040.355,2194.859;Inherit;False;Property;_RimPower;Rim Power;25;0;Create;True;0;0;0;False;0;False;3;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;68;-1900,1500;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;113;-1691.123,-2119.463;Inherit;False;100;scale;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;54;-1851,774;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.FresnelNode;77;-1630.354,2097.859;Inherit;False;Standard;WorldNormal;ViewDir;False;False;5;0;FLOAT3;0,0,1;False;4;FLOAT3;0,0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;5;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;41;-1425.404,159.741;Inherit;False;10;FoilZone;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;40;-1405.404,-53.25903;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.PowerNode;70;-1700,1550;Inherit;False;False;2;0;FLOAT;0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.ParallaxMappingNode;112;-1331.186,-2508.969;Inherit;False;Normal;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ColorNode;80;-1630.354,2297.859;Inherit;False;Property;_RimColor;Rim Color;23;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;55;-1992,947;Inherit;False;Property;_SparkleIntensity;Sparkle Intensity;22;0;Create;True;0;0;0;False;0;False;2;0;0;10;0;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;7;-2309.095,-1155.741;Inherit;False;CardMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;71;-1695,1757;Inherit;False;Property;_SweepColor;Sweep Color;21;0;Create;True;0;0;0;False;0;False;2,2,2,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;81;-1380.354,2147.859;Inherit;False;2;2;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;82;-1380.354,2297.859;Inherit;False;7;CardMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;73;-1450,1750;Inherit;False;7;CardMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;90;-1740,-1620;Inherit;False;799.5542;884.8885;Marco - tinte por tipo + metal;10;19;23;22;17;21;20;18;14;16;15;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;42;-1252.404,46.74097;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;4;-2571.095,-1360.741;Inherit;False;LabelMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;56;-1619,813;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;43;-1405.404,246.741;Inherit;False;Property;_FoilIntensity;Foil Intensity;29;0;Create;True;0;0;0;False;0;False;1;0;0;5;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;72;-1450,1600;Inherit;False;2;2;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;115;-972.6577,-2354.634;Inherit;True;Property;_TextureSample3;Texture Sample 3;32;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;117;-888.2186,-2126.856;Inherit;False;100;scale;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;118;-850.4418,-2004.634;Inherit;False;98;ViewDir;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.GetLocalVarNode;57;-1618,984;Inherit;False;10;FoilZone;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;83;-1180.353,2197.859;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;84;-1180.353,2347.859;Inherit;False;Property;_UseRim;Use Rim;16;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;15;-1705,-1177;Inherit;False;Property;_TypeColor;Type Color;9;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;3;-2601.095,-1480.741;Inherit;False;FrameMask;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;75;-1367,1823;Inherit;False;Property;_UseSweep;Use Sweep;19;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;74;-1250,1650;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.ParallaxMappingNode;116;-523.7809,-2509.078;Inherit;False;Normal;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;120;-392.6628,-2030.191;Inherit;False;Property;_LabelDepth;Label Depth;33;0;Create;True;0;0;0;False;0;False;0.6;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.ColorNode;16;-1706,-1353;Inherit;False;Property;_FrameTint;Frame Tint;8;0;Create;True;0;0;0;False;0;False;1,1,1,1;0,0,0,0;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;45;-1255.404,346.741;Inherit;False;Property;_UseFoil;Use Foil;18;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;59;-1422,1071;Inherit;False;Property;_UseSparkle;Use Sparkle;17;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;58;-1397,867;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;44;-1105.404,146.741;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;121;-343.7765,-2154.627;Inherit;False;4;LabelMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;76;-1050,1700;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;85;-980.3531,2247.859;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;18;-1451,-1085;Inherit;False;3;FrameMask;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;17;-1450,-1250;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;46;-957.0036,246.741;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;119;-206.0042,-2359.078;Inherit;True;Property;_TextureSample4;Texture Sample 4;32;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;122;-91.55418,-2113.52;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;95;-620.9935,430;Inherit;False;445.7898;1511.911;SUMA;3;88;86;87;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SamplerNode;14;-1700,-1550;Inherit;True;Property;_CardBase;Card Base;3;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;60;-1210,890;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.LerpOp;19;-1203,-1356;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.LerpOp;123;206.2188,-2259.078;Inherit;False;3;0;FLOAT;1;False;1;FLOAT;0;False;2;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;86;-580.9935,500;Inherit;True;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleAddOpNode;87;-580.9935,1700;Inherit;True;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;20;-1546,-979;Inherit;False;Property;_FrameMetallic;Frame Metallic;5;0;Create;True;0;0;0;False;0;False;0;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;21;-1537,-873;Inherit;False;Property;_FrameSmoothness;Frame Smoothness;10;0;Create;True;0;0;0;False;0;False;0.5;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;23;-1177,-894;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.WireNode;96;-779.2966,-1358.942;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleAddOpNode;88;-380.9935,1000;Inherit;True;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;22;-1144,-1053;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;124;-506.2466,-1293.29;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.StandardSurfaceOutputNode;0;359.6428,-571.8542;Float;False;True;-1;2;ASEMaterialInspector;0;0;Standard;PI04 Carta/Card Master;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;Back;0;False;-1;0;False;-1;False;0;False;-1;0;False;-1;False;0;Masked;0.5;True;True;0;False;TransparentCutout;;AlphaTest;All;14;all;True;True;True;True;0;False;-1;False;0;False;-1;255;False;-1;255;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;-1;False;2;15;10;25;False;0.5;True;0;0;False;-1;0;False;-1;0;0;False;-1;0;False;-1;0;False;-1;0;False;-1;0;False;0;0,0,0,0;VertexOffset;True;False;Cylindrical;False;Relative;0;;0;-1;-1;-1;0;False;0;0;False;-1;-1;0;False;-1;0;0;0;False;0.1;False;-1;0;False;-1;False;16;0;FLOAT3;0,0,0;False;1;FLOAT3;0,0,0;False;2;FLOAT3;0,0,0;False;3;FLOAT;0;False;4;FLOAT;0;False;5;FLOAT;0;False;6;FLOAT3;0,0,0;False;7;FLOAT3;0,0,0;False;8;FLOAT;0;False;9;FLOAT;0;False;10;FLOAT;0;False;13;FLOAT3;0,0,0;False;11;FLOAT3;0,0,0;False;12;FLOAT3;0,0,0;False;14;FLOAT4;0,0,0,0;False;15;FLOAT3;0,0,0;False;0
WireConnection;12;0;11;1
WireConnection;12;1;11;2
WireConnection;13;0;12;0
WireConnection;25;0;24;1
WireConnection;25;1;24;2
WireConnection;98;0;97;0
WireConnection;100;0;99;0
WireConnection;103;0;101;0
WireConnection;103;1;102;0
WireConnection;63;0;62;0
WireConnection;27;0;25;0
WireConnection;27;1;26;0
WireConnection;30;0;28;0
WireConnection;30;1;29;0
WireConnection;31;0;27;0
WireConnection;31;1;30;0
WireConnection;64;0;61;0
WireConnection;64;1;63;0
WireConnection;5;0;1;1
WireConnection;5;1;2;1
WireConnection;104;0;102;0
WireConnection;104;1;103;1
WireConnection;104;2;105;0
WireConnection;104;3;106;0
WireConnection;6;0;5;0
WireConnection;66;0;64;0
WireConnection;66;1;65;0
WireConnection;32;1;31;0
WireConnection;48;0;47;1
WireConnection;48;1;47;2
WireConnection;107;0;101;0
WireConnection;107;1;104;0
WireConnection;35;1;36;0
WireConnection;35;3;37;0
WireConnection;9;0;2;1
WireConnection;9;1;6;0
WireConnection;9;2;8;0
WireConnection;67;0;66;0
WireConnection;34;0;32;0
WireConnection;34;1;33;0
WireConnection;108;0;104;0
WireConnection;108;1;107;1
WireConnection;108;2;109;0
WireConnection;108;3;110;0
WireConnection;50;0;49;0
WireConnection;50;1;48;0
WireConnection;38;0;34;0
WireConnection;38;1;35;0
WireConnection;52;0;50;0
WireConnection;52;1;51;0
WireConnection;111;0;101;0
WireConnection;111;1;108;0
WireConnection;10;0;9;0
WireConnection;68;0;67;0
WireConnection;54;0;53;0
WireConnection;54;1;52;0
WireConnection;77;2;78;0
WireConnection;77;3;79;0
WireConnection;40;0;38;0
WireConnection;40;1;39;1
WireConnection;70;0;68;0
WireConnection;70;1;69;0
WireConnection;112;0;108;0
WireConnection;112;1;111;1
WireConnection;112;2;113;0
WireConnection;112;3;114;0
WireConnection;7;0;6;0
WireConnection;81;0;77;0
WireConnection;81;1;80;0
WireConnection;42;0;40;0
WireConnection;42;1;41;0
WireConnection;4;0;2;1
WireConnection;56;0;54;0
WireConnection;56;1;55;0
WireConnection;72;0;70;0
WireConnection;72;1;71;0
WireConnection;115;0;101;0
WireConnection;115;1;112;0
WireConnection;83;0;81;0
WireConnection;83;1;82;0
WireConnection;3;0;1;1
WireConnection;74;0;72;0
WireConnection;74;1;73;0
WireConnection;116;0;112;0
WireConnection;116;1;115;1
WireConnection;116;2;117;0
WireConnection;116;3;118;0
WireConnection;58;0;56;0
WireConnection;58;1;57;0
WireConnection;44;0;42;0
WireConnection;44;1;43;0
WireConnection;76;0;74;0
WireConnection;76;1;75;0
WireConnection;85;0;83;0
WireConnection;85;1;84;0
WireConnection;17;0;16;0
WireConnection;17;1;15;0
WireConnection;46;0;44;0
WireConnection;46;1;45;0
WireConnection;119;0;101;0
WireConnection;119;1;116;0
WireConnection;122;0;121;0
WireConnection;122;1;120;0
WireConnection;60;0;58;0
WireConnection;60;1;59;0
WireConnection;19;0;14;0
WireConnection;19;1;17;0
WireConnection;19;2;18;0
WireConnection;123;1;119;1
WireConnection;123;2;122;0
WireConnection;86;0;46;0
WireConnection;86;1;60;0
WireConnection;87;0;76;0
WireConnection;87;1;85;0
WireConnection;23;0;18;0
WireConnection;23;1;21;0
WireConnection;96;0;14;4
WireConnection;88;0;86;0
WireConnection;88;1;87;0
WireConnection;22;0;18;0
WireConnection;22;1;20;0
WireConnection;124;0;19;0
WireConnection;124;1;123;0
WireConnection;0;0;124;0
WireConnection;0;2;88;0
WireConnection;0;3;22;0
WireConnection;0;4;23;0
WireConnection;0;10;96;0
ASEEND*/
//CHKSM=44725D4AD13E036F561A02AC046FFD101C1C7DD1