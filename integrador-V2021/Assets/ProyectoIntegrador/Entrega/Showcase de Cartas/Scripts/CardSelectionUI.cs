using UnityEngine;
using UnityEngine.UI;

// Elementos de UI / Sprite ligados a la carta seleccionada 

public class CardSelectionUI : MonoBehaviour
{
    [Header("Barra de vida (UI)")]
    [SerializeField] private Image healthBar;
    [Tooltip("Hasta dónde se llena (1 = vida completa).")]
    [SerializeField, Range(0f, 1f)] private float maxFill = 1f;

    [Header("Círculo mágico (Sprite)")]
    [SerializeField] private SpriteRenderer circle;
    [Tooltip("Qué tan atrás de la carta va el círculo (queda detrás del mundo de la ventana).")]
    [SerializeField, Range(0f, 3f)] private float distanceBehind = 1.7f;
    [Tooltip("Tamaño del círculo respecto del alto de la carta, visto desde la cámara.")]
    [SerializeField, Range(0.5f, 3f)] private float sizeFactor = 1.6f;
    [SerializeField] private Color hadaColor = new Color(0.5f, 1f, 0.6f);
    [SerializeField] private Color magoColor = new Color(0.75f, 0.5f, 1f);
    [SerializeField] private Color trampaColor = new Color(0.75f, 0.75f, 0.75f);
    [SerializeField] private Color monstruoColor = new Color(1f, 0.3f, 0.25f);

    [Header("Animación")]
    [SerializeField, Range(0.5f, 5f)] private float showSpeed = 1.5f;

    static readonly int FillId = Shader.PropertyToID("_Fill");
    static readonly int AlphaId = Shader.PropertyToID("_Alpha");
    static readonly int RevealId = Shader.PropertyToID("_Reveal");

    Camera cam;
    Material barMat, circleMat;   // copias propias
    CardInteraction lastCard;     
    float show;                   // 0 = oculto, 1 = visible

    void Awake()
    {
        cam = Camera.main;
        barMat = new Material(healthBar.material);
        healthBar.material = barMat;
        circleMat = new Material(circle.sharedMaterial);
        circle.sharedMaterial = circleMat;
        Apply();
    }

    void Update()
    {
        if (CardInteraction.Focused != null) lastCard = CardInteraction.Focused;
        show = Mathf.MoveTowards(show, CardInteraction.Focused != null ? 1f : 0f, Time.deltaTime * showSpeed);
        Apply();
    }

    void Apply()
    {
        float s = Mathf.SmoothStep(0f, 1f, show);

        //Barra de vida
        barMat.SetFloat(AlphaId, Mathf.Clamp01(show * 3f));
        barMat.SetFloat(FillId, Mathf.SmoothStep(0f, 1f, Mathf.Clamp01((show - 0.25f) / 0.75f)) * maxFill);

        //Círculo de la carta
        circle.enabled = show > 0f && lastCard != null;
        if (!circle.enabled) return;
        Transform face = lastCard.Face.transform;
        Vector3 dir = (face.position - cam.transform.position).normalized;
        float dCard = Vector3.Distance(cam.transform.position, face.position);
        
        circle.transform.position = face.position + dir * distanceBehind;
        circle.transform.rotation = Quaternion.LookRotation(cam.transform.forward, cam.transform.up);
        circle.transform.localScale = Vector3.one * face.lossyScale.y * sizeFactor * (dCard + distanceBehind) / dCard;
        circle.color = TypeColor(lastCard.Type);
        circleMat.SetFloat(RevealId, s * 1.2f);   // aparece del centro hacia afuera
    }

    Color TypeColor(CardInteraction.CardType type)
    {
        switch (type)
        {
            case CardInteraction.CardType.Hada: return hadaColor;
            case CardInteraction.CardType.Mago: return magoColor;
            case CardInteraction.CardType.Trampa: return trampaColor;
            default: return monstruoColor;
        }
    }

    void OnDestroy()
    {
        if (barMat != null) Destroy(barMat);
        if (circleMat != null) Destroy(circleMat);
    }
}
