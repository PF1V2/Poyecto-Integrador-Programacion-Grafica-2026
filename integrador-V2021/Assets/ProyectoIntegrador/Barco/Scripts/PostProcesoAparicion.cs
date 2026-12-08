using UnityEngine;

[RequireComponent(typeof(Camera))]
public class PostProcesoAparicion : MonoBehaviour
{
    [SerializeField] private Shader shaderPostProceso;

    [Range(0f, 1f)] public float intensidad;

    [Header("Distorsion")]
    [SerializeField] private float frecuenciaDistorsion = 40f;
    [SerializeField] private float velocidadDistorsion = 10f;
    [SerializeField] private float fuerzaDistorsion = 0.015f;

    [Header("Camera shake")]
    [SerializeField] private float fuerzaTemblor = 0.12f;

    [Header("Relampagos")]
    [SerializeField] private Color colorRelampago = new Color(0.8f, 0.85f, 1f);
    [SerializeField] private float brilloRelampago = 0.6f;
    [SerializeField] private float duracionRelampago = 0.2f;
    [SerializeField] private Vector2 esperaEntreRelampagos = new Vector2(3f, 8f);

    private Material material;
    private Vector3 posicionInicial;
    private float relampago;
    private float proximoRelampago;

    private void Awake()
    {
        material = new Material(shaderPostProceso);
        posicionInicial = transform.localPosition;
        proximoRelampago = Time.time + Random.Range(esperaEntreRelampagos.x, esperaEntreRelampagos.y);
    }

    private void Update()
    {
        if (Time.time >= proximoRelampago)
        {
            relampago = 1f;
            proximoRelampago = Time.time + Random.Range(esperaEntreRelampagos.x, esperaEntreRelampagos.y);
        }
        relampago = Mathf.Max(0f, relampago - Time.deltaTime / duracionRelampago);
    }

    private void LateUpdate()
    {
        transform.localPosition = posicionInicial + Random.insideUnitSphere * (fuerzaTemblor * intensidad);
    }

    private void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if (intensidad <= 0f && relampago <= 0f)
        {
            Graphics.Blit(source, destination);
            return;
        }

        material.SetFloat("_Intensidad", intensidad);
        material.SetFloat("_FrecuenciaDistorsion", frecuenciaDistorsion);
        material.SetFloat("_VelocidadDistorsion", velocidadDistorsion);
        material.SetFloat("_FuerzaDistorsion", fuerzaDistorsion);
        material.SetColor("_ColorRelampago", colorRelampago);
        material.SetFloat("_Relampago", relampago * brilloRelampago);
        Graphics.Blit(source, destination, material);
    }

    private void OnDestroy()
    {
        Destroy(material);
    }
}
