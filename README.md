# ECS Nginx Demo

## Popis

Tento projekt nasazuje nginx aplikaci na AWS ECS pomocí Terraform
a GitHub Actions. Region: `eu-central-1`.

### Architektura

* **AWS ECS Fargate cluster** — 2 tasky ve 2 AZ, `nginx:alpine`, 256 CPU / 512 MB
* **Application Load Balancer** — target group (`target_type = ip`, health check `/`), listener :80
* **Security Groups** — ALB z internetu, ECS tasky pouze z ALB SG
* **Existující default VPC** — přes konstrukci `data`, vlastní VPC se nevytváří
* **CloudWatch logging** — log group `/ecs/lesson7` + IAM execution role
* **Terraform state** — S3 backend

### Nasazení

1. Naklonujte tento repozitář.
2. Nastavte **GitHub Secrets**:
   * `AWS_ACCESS_KEY_ID`
   * `AWS_SECRET_ACCESS_KEY`
3. Vytvořte S3 bucket pro Terraform state (jméno musí být globálně unikátní).
4. Upravte backend konfiguraci v `main.tf` — backend neumí proměnné, jméno bucketu
   musí být literál.
5. Push do `main` branch spustí automatické nasazení.

Pull request proti `main` spustí pouze `terraform plan`, push do `main` provede
`terraform apply`.

### Použití

Po úspěšném nasazení je aplikace dostupná na URL z výstupu GitHub Actions
(krok *Output ALB DNS*), případně lokálně přes `terraform output -raw alb_dns_name`.

Nasazená aplikace:

**http://ecs-nginx-demo-alb-1156502253.eu-central-1.elb.amazonaws.com**

DNS jméno generuje AWS při vytvoření ALB — je unikátní pro každé nasazení
a po `terraform destroy` zaniká.

![Beh aplikace](screenshot.png)

### Bonusy

* **Custom nginx stránka** — vlastní obsah přes `command` override v task definition
* **CloudWatch logging** — `awslogs` log driver + IAM execution role
* **Multiple availability zones** — 2 tasky rozprostřené do 2 AZ

### Čištění

Pro smazání všech vytvořených zdrojů spusťte:

```bash
terraform destroy -auto-approve
```

S3 bucket se state souborem byl vytvořen mimo Terraform, `destroy` ho nesmaže.
