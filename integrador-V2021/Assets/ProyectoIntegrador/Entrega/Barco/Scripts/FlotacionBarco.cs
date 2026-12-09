using UnityEngine;

public class FlotacionBarco : MonoBehaviour
{
    [Header("Subir y bajar")]
    [SerializeField] private float amplitudAltura = 0.15f;
    [SerializeField] private float velocidadOla = 2f;

    [Header("Balanceo")]
    [SerializeField] private float anguloCabeceo = 4f;
    [SerializeField] private float anguloRolido = 6f;
    [SerializeField] private float velocidadRolido = 1.3f;

    [Header("Aparicion del kraken")]
    [SerializeField] private PostProcesoAparicion postProceso;
    [SerializeField] private float agitacionExtra = 2f;

    private Vector3 posicionInicial;
    private Quaternion rotacionInicial;

    private void Start()
    {
        posicionInicial = transform.position;
        rotacionInicial = transform.rotation;
    }

    private void Update()
    {
        float agitacion = 1f;
        if (postProceso != null)
            agitacion += postProceso.intensidad * agitacionExtra;

        float t = Time.time * velocidadOla;

        float altura = Mathf.Sin(t) * amplitudAltura * agitacion;
        float cabeceo = Mathf.Cos(t) * anguloCabeceo * agitacion;
        float rolido = Mathf.Sin(Time.time * velocidadRolido) * anguloRolido * agitacion;

        transform.position = posicionInicial + Vector3.up * altura;
        transform.rotation = rotacionInicial * Quaternion.Euler(cabeceo, 0f, rolido);
    }
}
