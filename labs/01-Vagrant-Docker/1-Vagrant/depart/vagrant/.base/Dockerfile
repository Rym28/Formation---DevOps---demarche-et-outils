# Machine de base : Ubuntu avec SSH et le compte « vagrant », l'équivalent d'une « box » Vagrant
FROM ubuntu:24.04
RUN apt-get update -q \
 && apt-get install -y -q --no-install-recommends openssh-server sudo ca-certificates \
 && mkdir -p /run/sshd && userdel -r ubuntu && useradd -m -u 1000 -s /bin/bash vagrant \
 && echo 'vagrant ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/vagrant
# Clé publique « insecure » de Vagrant : connue de tous, remplacée dès la première connexion
ADD --chown=vagrant:vagrant --chmod=600 https://raw.githubusercontent.com/hashicorp/vagrant/main/keys/vagrant.pub /home/vagrant/.ssh/authorized_keys
RUN chown vagrant:vagrant /home/vagrant/.ssh && chmod 700 /home/vagrant/.ssh
CMD ["/usr/sbin/sshd", "-D"]
