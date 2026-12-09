using UnityEngine;

public class AparicionKraken : MonoBehaviour
{
    [SerializeField] private KeyCode teclaAparicion = KeyCode.Space;
    [SerializeField] private Transform[] tentaculos;
    [SerializeField] private float profundidad = 2f;
    [SerializeField] private float duracionSubida = 1.2f;
    [SerializeField] private float duracionEfecto = 1.6f;
    [SerializeField] private PostProcesoAparicion postProceso;
    [SerializeField] private SpriteRenderer alerta;

    [Header("Movimiento")]
    [SerializeField] private float velocidadGiro = 15f;
    [SerializeField] private float amplitudBalanceo = 0.25f;
    [SerializeField] private float velocidadBalanceo = 1.5f;

    [Header("Sombra bajo el agua (Projector)")]
    [SerializeField] private Projector sombra;
    [SerializeField] private float opacidadSombra = 0.85f;

    private Vector3[] posicionesFinales;
    private float tiempo = -1f;
    private bool afuera;
    private Material materialSombra;

    private void Start()
    {
        posicionesFinales = new Vector3[tentaculos.Length];
        for (int i = 0; i < tentaculos.Length; i++)
        {
            posicionesFinales[i] = tentaculos[i].localPosition;
        }
        MoverTentaculos(0f);
        alerta.enabled = false;

        materialSombra = new Material(sombra.material);
        sombra.material = materialSombra;
        materialSombra.SetFloat("_Opacidad", opacidadSombra);
    }

    private void Update()
    {
        if (Input.GetKeyDown(teclaAparicion))
        {
            tiempo = 0f;
            afuera = false;
            alerta.enabled = true;
        }

        transform.Rotate(0f, velocidadGiro * Time.deltaTime, 0f);
        sombra.transform.RotateAround(transform.position, Vector3.up, velocidadGiro * Time.deltaTime);

        if (afuera)
        {
            for (int i = 0; i < tentaculos.Length; i++)
            {
                float balanceo = Mathf.Sin(Time.time * velocidadBalanceo + i) * amplitudBalanceo;
                tentaculos[i].localPosition = posicionesFinales[i] + Vector3.up * balanceo;
            }
        }

        if (tiempo < 0f) return;

        tiempo += Time.deltaTime;
        float subida = Mathf.Clamp01(tiempo / duracionSubida);
        if (!afuera) MoverTentaculos(subida);
        if (subida >= 1f) afuera = true;
        materialSombra.SetFloat("_Opacidad", opacidadSombra * (1f - subida));

        float t = tiempo / duracionEfecto;
        postProceso.intensidad = t < 1f ? Mathf.Sin(t * Mathf.PI) : 0f;

        if (t >= 1f)
        {
            alerta.enabled = false;
            tiempo = -1f;
        }
    }

    private void MoverTentaculos(float subida)
    {
        for (int i = 0; i < tentaculos.Length; i++)
        {
            Vector3 oculto = posicionesFinales[i] + Vector3.down * profundidad;
            tentaculos[i].localPosition = Vector3.Lerp(oculto, posicionesFinales[i], subida);
        }
    }

    private void OnDestroy()
    {
        if (materialSombra != null) Destroy(materialSombra);
    }
}
