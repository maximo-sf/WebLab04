#
# Copiar ficheros de configuración de apache2 que incluyen:
#
# - apache2.conf,
# - apolo.olimpo.test.conf
# - atenea.olimpo.test.conf
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/

#
# Habilitar los servidores virtuales
#

a2ensite apolo.olimpo.test.conf
a2ensite atenea.olimpo.test.conf

#
# Autentificacion del user basica de /privado

htpasswd -cbB /etc/apache2/.htpasswd-apolo alumno usuario
chown root:www-data /etc/apache2/.htpasswd-apolo
chmod 640 /etc/apache2/.htpasswd-apolo

#
# Cortafuegos: puertos de ssh, http y https
#

apt-get install -y ufw
ufw allow ssh
ufw allow http
ufw allow https
ufw --force enable

#
# Certificado autofirmado con el fichero olimpo.cnf
#

a2enmod ssl

openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
    -keyout /etc/ssl/private/olimpo.test.key \
    -out /etc/ssl/certs/olimpo.test.crt \
    -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf

chown root:ssl-cert /etc/ssl/private/olimpo.test.key
chmod 640 /etc/ssl/private/olimpo.test.key
chown root:root /etc/ssl/certs/olimpo.test.crt
chmod 644 /etc/ssl/certs/olimpo.test.crt

#
# Sitios virtuales con SSL
#

cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/

a2ensite apolo.olimpo.test.ssl.conf
a2ensite atenea.olimpo.test.ssl.conf

#
# Reiniciar el servicio
#

systemctl restart apache2
systemctl status apache2