using UnityEngine;
using UnityEngine.SceneManagement;

public class CambioScene : MonoBehaviour
{
    private static CambioScene instancia;

    [Header("Configuración de Escenas")]
    [Tooltip("Nombre exacto de la escena que se cargará al presionar 1")]
    [SerializeField] private string escena1;

    [Tooltip("Nombre exacto de la escena que se cargará al presionar 2")]
    [SerializeField] private string escena2;

    void Awake()
    {
        if (instancia != null && instancia != this)
        {
            Destroy(gameObject);
            return;
        }

        instancia = this;
        DontDestroyOnLoad(gameObject);
    }

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.Alpha1) || Input.GetKeyDown(KeyCode.Keypad1))
        {
            CambiarEscena(escena1);
        }
        else if (Input.GetKeyDown(KeyCode.Alpha2) || Input.GetKeyDown(KeyCode.Keypad2))
        {
            CambiarEscena(escena2);
        }
    }

    public void CambiarEscena(string nombreEscena)
    {
        if (string.IsNullOrEmpty(nombreEscena))
        {
            Debug.LogWarning("CambioScene: El nombre de la escena está vacío.", this);
            return;
        }

        SceneManager.LoadScene(nombreEscena);
    }
}
