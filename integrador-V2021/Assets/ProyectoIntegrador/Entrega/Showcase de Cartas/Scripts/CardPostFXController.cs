using UnityEngine;

// Post-proceso de la cámara ligado a las cartas 

[RequireComponent(typeof(Camera))]
public class CardPostFXController : MonoBehaviour
{
    [System.Serializable]
    public class FXProfile
    {
        public CardInteraction.CardType type;
        [Range(0f, 0.05f)] public float distortAmount;
        [Range(0f, 1f)] public float grayAmount;
        [Range(0f, 4f)] public float bloomIntensity;
        [Tooltip("Desde qué brillo empieza a resplandecer. Más bajo = brilla más cosas.")]
        [Range(0f, 2f)] public float bloomThreshold = 0.8f;
        public Color bloomTint = Color.white;
        [Range(0f, 1f)] public float vignetteAmount;
        public Color vignetteColor = Color.black;
    }

    [SerializeField] private Shader shader;   // PI04 Carta/PostFX Cartas
    [Tooltip("Qué tan rápido entran y salen los efectos.")]
    [SerializeField, Range(0.5f, 10f)] private float blendSpeed = 3f;
    [Tooltip("Achicar la imagen la vuelve borrosa: es la base del bloom.")]
    [SerializeField, Range(2, 16)] private int bloomDownsample = 8;

    [SerializeField] private FXProfile[] profiles =
    {
        new FXProfile { type = CardInteraction.CardType.Hada,     bloomIntensity = 1.2f, bloomTint = new Color(0.7f, 1f, 0.75f), vignetteAmount = 0.25f, vignetteColor = new Color(0.9f, 1f, 0.9f) },
        new FXProfile { type = CardInteraction.CardType.Mago,     bloomIntensity = 1.2f, bloomTint = new Color(0.8f, 0.6f, 1f) },
        new FXProfile { type = CardInteraction.CardType.Trampa,   distortAmount = 0.012f, grayAmount = 0.6f },
        new FXProfile { type = CardInteraction.CardType.Monstruo, vignetteAmount = 0.6f, vignetteColor = new Color(0.45f, 0f, 0f) },
    };

    static readonly int DistortAmountId = Shader.PropertyToID("_DistortAmount");
    static readonly int GrayAmountId = Shader.PropertyToID("_GrayAmount");
    static readonly int BloomIntensityId = Shader.PropertyToID("_BloomIntensity");
    static readonly int BloomThresholdId = Shader.PropertyToID("_BloomThreshold");
    static readonly int BloomTintId = Shader.PropertyToID("_BloomTint");
    static readonly int BloomTexId = Shader.PropertyToID("_BloomTex");
    static readonly int VignetteAmountId = Shader.PropertyToID("_VignetteAmount");
    static readonly int VignetteColorId = Shader.PropertyToID("_VignetteColor");

    Material material;
    // Valores actuales
    float distort, gray, bloom, vignette, threshold = 0.8f;
    Color bloomTint = Color.white, vignetteColor = Color.black;

    void Awake()
    {
        material = new Material(shader);   
        // La distorsión usa Screen Depth para afectar solo el fondo
        
        GetComponent<Camera>().depthTextureMode |= DepthTextureMode.Depth;
    }

    void Update()
    {
        FXProfile target = null;
        if (CardInteraction.Focused != null)
            foreach (var p in profiles)
                if (p.type == CardInteraction.Focused.Type) target = p;

        float t = Time.deltaTime * blendSpeed;
        distort = Mathf.Lerp(distort, target != null ? target.distortAmount : 0f, t);
        gray = Mathf.Lerp(gray, target != null ? target.grayAmount : 0f, t);
        bloom = Mathf.Lerp(bloom, target != null ? target.bloomIntensity : 0f, t);
        vignette = Mathf.Lerp(vignette, target != null ? target.vignetteAmount : 0f, t);
        // Los colores solo cambian mientras hay carta
        if (target != null)
        {
            threshold = Mathf.Lerp(threshold, target.bloomThreshold, t);
            bloomTint = Color.Lerp(bloomTint, target.bloomTint, t);
            vignetteColor = Color.Lerp(vignetteColor, target.vignetteColor, t);
        }

        material.SetFloat(DistortAmountId, distort);
        material.SetFloat(GrayAmountId, gray);
        material.SetFloat(BloomIntensityId, bloom);
        material.SetFloat(BloomThresholdId, threshold);
        material.SetColor(BloomTintId, bloomTint);
        material.SetFloat(VignetteAmountId, vignette);
        material.SetColor(VignetteColorId, vignetteColor);
    }

    void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        // Bloom: RenderTexture
        // Se achica en dos pasos para que el borroso sea mas suave.
        RenderTexture half = RenderTexture.GetTemporary(source.width / 2, source.height / 2, 0, source.format);
        RenderTexture small = RenderTexture.GetTemporary(source.width / bloomDownsample, source.height / bloomDownsample, 0, source.format);
        Graphics.Blit(source, half);
        Graphics.Blit(half, small);
        material.SetTexture(BloomTexId, small);

        Graphics.Blit(source, destination, material);  

        // Liberar la memoria
        RenderTexture.ReleaseTemporary(half);
        RenderTexture.ReleaseTemporary(small);
    }

    void OnDestroy()
    {
        if (material != null) Destroy(material);
    }
}
