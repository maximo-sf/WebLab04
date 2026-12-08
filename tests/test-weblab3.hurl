# Apolo redirect
GET http://192.168.57.11/
Host: apolo.olimpo.test
HTTP 302
[Asserts]
header "Location" == "https://apolo.olimpo.test/"

# Apolo work
GET https://192.168.57.11/
Host: apolo.olimpo.test
[Options]
insecure: true
HTTP 200

# Atenea redirect
GET http://192.168.57.11/
Host: atenea.olimpo.test
HTTP 302
[Asserts]
header "Location" == "https://atenea.olimpo.test/"

# Atenea work
GET https://192.168.57.11/
Host: atenea.olimpo.test
[Options]
insecure: true
HTTP 200
