# Suite de comprobación HTTP para weblab-2 (ejecución desde el host)
# Comando: hurl --test tests/test-weblab2.hurl

# --- Restricciones de red y dominio ---

# Desde el host (192.168.57.1) no debe permitirse el paso a /solo-ip/
GET http://192.168.57.11/solo-ip/
Host: apolo.olimpo.test
HTTP 403

# El host queda fuera de olimpo.test, así que /solo-dominio/ responde OK
GET http://192.168.57.11/solo-dominio/
Host: apolo.olimpo.test
HTTP 200
[Asserts]
body contains "Acceso permitido"

# --- Autenticación básica en /privado/ ---

# Petición anónima rechazada con 401
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
HTTP 401

# Clave no válida rechazada con 401
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: incorrecta
HTTP 401

# Credenciales válidas devuelven 200 y el contenido esperado
GET http://192.168.57.11/privado/
Host: apolo.olimpo.test
[BasicAuth]
alumno: usuario
HTTP 200
[Asserts]
body contains "Contenido privado de Apolo"