using System;
using System.Collections.Generic;
using UnityEngine;

// Interacción de una carta (va en la raíz de cada carta).

public class CardInteraction : MonoBehaviour
{
    public enum CardType { Monstruo, Trampa, Mago, Hada }
    public enum Rarity { Comun, Rara, Holo, Secreta }

    
    public static event Action<CardInteraction> OnCardPlayed;
    
    public static CardInteraction Selected { get; private set; }
    
    public static CardInteraction Focused { get; private set; }

    
    static readonly List<CardInteraction> all = new List<CardInteraction>();
    static int hoverFrame = -1, clickFrame = -1;
    static CardInteraction hoveredCard;

    [Header("Carta")]
    [SerializeField] private CardType cardType = CardType.Monstruo;
    [SerializeField] private Rarity rarity = Rarity.Comun;
    [Tooltip("Frente de la carta (Quad con el material CardMaster).")]
    [SerializeField] private Renderer cardFace;
    [Tooltip("Materiales en orden: Común, Rara, Holo, Secreta.")]
    [SerializeField] private Material[] rarityMaterials = new Material[4];

    [Header("Tilt")]
    [SerializeField, Range(0f, 30f)] private float maxTilt = 15f;
    [SerializeField, Range(1f, 20f)] private float tiltSpeed = 8f;

    [Header("Hover")]
    [SerializeField, Range(0f, 0.5f)] private float hoverLift = 0.15f;
    [SerializeField, Range(1f, 20f)] private float hoverSpeed = 8f;
    [SerializeField, Range(0f, 3f)] private float hoverRimBoost = 0.8f;

    [Header("Selección (click)")]
    [Tooltip("Distancia a la cámara a la que queda la carta seleccionada.")]
    [SerializeField, Range(0.5f, 5f)] private float focusDistance = 1.4f;
    [Tooltip("Escala de la carta seleccionada. Más chica y más cerca se ve igual de grande, pero su mundo interior " +
             "(fondo y personaje, que están detrás de la carta) queda por delante de las otras cartas y no lo tapan.")]
    [SerializeField, Range(0.2f, 1f)] private float focusScale = 0.75f;
    [SerializeField, Range(0.5f, 10f)] private float focusSpeed = 2.5f;
    [SerializeField, Range(0f, 5f)] private float playFlash = 2f;
    [SerializeField, Range(0.5f, 10f)] private float playFlashFade = 3f;

    public CardType Type => cardType;
    public Renderer Face => cardFace;
    public Rarity CurrentRarity => rarity;

    static readonly int UseRimId = Shader.PropertyToID("_UseRim");
    static readonly int RimIntensityId = Shader.PropertyToID("_RimIntensity");
    static readonly int UseSweepId = Shader.PropertyToID("_UseSweep");
    static readonly int SweepColorId = Shader.PropertyToID("_SweepColor");

    Camera cam;
    Collider faceCollider;
    MaterialPropertyBlock block;
    Vector3 pivot;            // centro del frente de la carta: la carta gira alrededor de este punto
    Vector3 startPos;
    Quaternion startRot;
    Vector3 startScale;
    Vector2 tilt;             // inclinación actual (x, y) en grados
    float hover;              // 0 = sin mouse, 1 = mouse encima
    float flash;              // destello al hacer click, se apaga solo
    float focus;              // 0 = en su lugar, 1 = en el centro de la pantalla

    void OnEnable() { all.Add(this); }
    void OnDisable()
    {
        all.Remove(this);
        if (Focused == this) Focused = null;
    }

    void Awake()
    {
        cam = Camera.main;
        block = new MaterialPropertyBlock();
        faceCollider = cardFace.GetComponent<Collider>();
        pivot = cardFace.bounds.center;
        startPos = transform.position;
        startRot = transform.rotation;
        startScale = transform.localScale;
        ApplyRarity();
    }

    void Update()
    {
        bool hovered = GetHoveredCard(cam) == this;
        if (hovered && Focused == null) Selected = this;

        // Click
        if (Input.GetMouseButtonDown(0) && clickFrame != Time.frameCount)
        {
            clickFrame = Time.frameCount;
            HandleClick(GetHoveredCard(cam));
        }

        //centro de la pantalla 
        focus = Mathf.MoveTowards(focus, Focused == this ? 1f : 0f, Time.deltaTime * focusSpeed);
        float f = Mathf.SmoothStep(0f, 1f, focus);
        Vector3 focusPoint = cam.transform.position + cam.transform.forward * focusDistance;
        Vector3 currentPivot = Vector3.Lerp(pivot, focusPoint, f);

        //Tilt
        Vector2 targetTilt = Vector2.zero;
        if (hovered)
        {
            Vector3 center = cam.WorldToScreenPoint(currentPivot);
            Vector2 delta = ((Vector2)Input.mousePosition - (Vector2)center) / (Screen.height * 0.2f);
            delta = Vector2.ClampMagnitude(delta, 1f);
            targetTilt = new Vector2(delta.y * maxTilt, -delta.x * maxTilt);
        }
        tilt = Vector2.Lerp(tilt, targetTilt, Time.deltaTime * tiltSpeed);
        hover = Mathf.MoveTowards(hover, hovered ? 1f : 0f, Time.deltaTime * hoverSpeed * 0.5f);
        flash = Mathf.MoveTowards(flash, 0f, Time.deltaTime * playFlashFade);

        // Girar alrededor del centro del frente (el pivote del objeto está lejos de la carta).
        
        Quaternion rot = startRot * Quaternion.Euler(tilt.x, tilt.y, 0f);
        float scale = Mathf.Lerp(1f, focusScale, f);
        Vector3 toCamera = (cam.transform.position - currentPivot).normalized;
        transform.rotation = rot;
        transform.localScale = startScale * scale;
        transform.position = currentPivot + rot * Quaternion.Inverse(startRot) * ((startPos - pivot) * scale)
                             + toCamera * hoverLift * Mathf.SmoothStep(0f, 1f, hover) * (1f - f);

        //cambiar rareza
        if (Selected == this)
        {
            if (Input.GetKeyDown(KeyCode.Alpha1)) SetRarity(Rarity.Comun);
            if (Input.GetKeyDown(KeyCode.Alpha2)) SetRarity(Rarity.Rara);
            if (Input.GetKeyDown(KeyCode.Alpha3)) SetRarity(Rarity.Holo);
            if (Input.GetKeyDown(KeyCode.Alpha4)) SetRarity(Rarity.Secreta);
        }

        UpdateHoverGlow();
    }

    //la carta seleccionada tapa a las de atras
   
    static CardInteraction GetHoveredCard(Camera camera)
    {
        if (hoverFrame == Time.frameCount) return hoveredCard;
        hoverFrame = Time.frameCount;
        hoveredCard = null;
        float best = float.MaxValue;
        Ray ray = camera.ScreenPointToRay(Input.mousePosition);
        foreach (var card in all)
        {
            if (card.faceCollider != null && card.faceCollider.Raycast(ray, out RaycastHit hit, 100f) && hit.distance < best)
            {
                best = hit.distance;
                hoveredCard = card;
            }
        }
        return hoveredCard;
    }

    // Click en una carta: la manda al centro / Click en la carta del centro -  vuelve a su lugar.
    static void HandleClick(CardInteraction clicked)
    {
        if (clicked == null || clicked == Focused)
        {
            Focused = null;
            return;
        }
        Focused = clicked;
        Selected = clicked;
        clicked.flash = 1f;
        OnCardPlayed?.Invoke(clicked);
    }

    // Sube rim y barrido - MaterialPropertyBlock.
    void UpdateHoverGlow()
    {
        if (hover <= 0f && flash <= 0f)
        {
            cardFace.SetPropertyBlock(null); // la carta queda igual que su material
            return;
        }

        Material mat = cardFace.sharedMaterial;
        float boost = hover + flash * playFlash;
        cardFace.GetPropertyBlock(block);
        block.SetFloat(UseRimId, Mathf.Max(mat.GetFloat(UseRimId), hover));
        block.SetFloat(RimIntensityId, mat.GetFloat(RimIntensityId) + hoverRimBoost * boost);
        block.SetFloat(UseSweepId, Mathf.Max(mat.GetFloat(UseSweepId), hover));
        block.SetColor(SweepColorId, mat.GetColor(SweepColorId) * (1f + flash * playFlash));
        cardFace.SetPropertyBlock(block);
    }

    public void SetRarity(Rarity newRarity)
    {
        rarity = newRarity;
        ApplyRarity();
    }

    void ApplyRarity()
    {
        int i = (int)rarity;
        if (cardFace != null && rarityMaterials != null && i < rarityMaterials.Length && rarityMaterials[i] != null)
            cardFace.sharedMaterial = rarityMaterials[i];
    }

    // Cambiar la rareza desde el inspector también cambia el material
    void OnValidate()
    {
        ApplyRarity();
    }
}
