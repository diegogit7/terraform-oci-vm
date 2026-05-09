# Terraform en Oracle Cloud (OCI) - Máquina Virtual

## 📋 Descripción

Este proyecto crea automáticamente una máquina virtual (VM) en **Oracle Cloud Infrastructure (OCI)** usando Terraform. Incluye:

- Red virtual (VCN)
- Subred pública
- Firewall (Security List) con puertos abiertos (22 SSH, 80 HTTP)
- VM con Oracle Linux 9
- Script de instalación de Docker (opcional)

## 🛠️ Tecnologías

- Terraform (v1.15+)
- Oracle Cloud Infrastructure (OCI)
- Bash / Cloud-Init

## 📁 Estructura del proyecto

terraform-oci-vm/
├── main.tf # Recursos principales (VCN, subnet, security list, instance)
├── variables.tf # Variables configurables
├── outputs.tf # Salidas (IP pública)
├── terraform.tfvars # Variables sensibles (NO se sube a GitHub)
├── security-list.tf # Firewall (opcional)
└── README.md
text


## 🚀 Cómo usarlo

### 1. Requisitos

- Cuenta en [Oracle Cloud](https://cloud.oracle.com) (Free Tier)
- API Key configurada (`~/.oci/config`)
- Terraform instalado

### 2. Configurar credenciales de Oracle

```bash
# Crear carpeta de configuración
mkdir -p ~/.oci

# Configurar archivo de credenciales
nano ~/.oci/config

Contenido:
ini

[DEFAULT]
user=ocid1.user.oc1..XXXXX
fingerprint=XX:XX:XX:XX:XX
tenancy=ocid1.tenancy.oc1..XXXXX
region=sa-santiago-1
key_file=~/.oci/oci_api_key.pem

3. Desplegar la VM
bash

git clone https://github.com/diegogit7/terraform-oci-vm.git
cd terraform-oci-vm

# Inicializar Terraform
terraform init

# Ver plan
terraform plan

# Crear infraestructura
terraform apply -auto-approve

4. Conectarse a la VM
bash

# Mostrar IP pública
terraform output

# Conectar por SSH
ssh opc@<IP_PUBLICA>

5. Destruir todo (al terminar)
bash

terraform destroy -auto-approve

🔧 Personalización

Editar variables.tf o terraform.tfvars para cambiar:
Variable	Descripción
tenancy_ocid	ID de tu cuenta Oracle
region	Región (ej: sa-santiago-1)
shape	Tipo de VM (VM.Standard.E2.1.Micro = Free Tier)
ssh_public_key	Tu clave pública SSH
⚠️ Limitaciones

    VM gratuita: 1 GB de RAM (insuficiente para Docker o Kubernetes)

    Para correr Docker/Kind dentro de la VM, se necesita al menos 4 GB RAM (shape pagado)

✅ Recursos creados
Recurso	Nombre	Propósito
VCN	vcn	Red virtual
Subnet	subnet	Red pública
Security List	security_list	Firewall (puertos 22, 80)
Instance	instance	VM con Oracle Linux 9
📦 Enlaces útiles

    Documentación de OCI

    Terraform Provider OCI

📄 Licencia

MIT
text


