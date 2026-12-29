Shader "Hidden/Exmod/Voyage"
{
    Properties
    {
        _MainTex("Portrait", 2D) = "black" {}
        _Distance("Distance", 2D) = "black" {}
    }

HLSLINCLUDE
#pragma target 3.5
#include "../Prints/Screen.hlsl"
#include "../Prints/Voyage.hlsl"
ENDHLSL

    SubShader
    {
        Tags { "RenderPipeline" = "UniversalPipeline" }
        ZTest Always ZWrite Off Cull Off

        Pass
        {
            Name "BalloonFest"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragBalloonFest
            ENDHLSL
        }

        Pass
        {
            Name "Giza"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragGiza
            ENDHLSL
        }

        Pass
        {
            Name "Cableway"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragCableway
            ENDHLSL
        }

        Pass
        {
            Name "Beacon"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragBeacon
            ENDHLSL
        }

        Pass
        {
            Name "Airliner"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragAirliner
            ENDHLSL
        }

        Pass
        {
            Name "IceShelf"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragIceShelf
            ENDHLSL
        }

        Pass
        {
            Name "SteamRail"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragSteamRail
            ENDHLSL
        }

        Pass
        {
            Name "PalmBeach"
            HLSLPROGRAM
            #pragma vertex VertPrint
            #pragma fragment FragPalmBeach
            ENDHLSL
        }
    }
}
