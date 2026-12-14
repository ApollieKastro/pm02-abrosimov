#!/usr/bin/env python3
import argparse
import datetime
import re
import subprocess
import sys
from decimal import Decimal

BASE_DATE = datetime.date(2026, 12, 14)
KEY_PATTERN = re.compile(r"^[A-Za-z][A-Za-z0-9]{1,30}$")
DB_NAME = "confectionery_brsmv07"
DB_USER = "voix"
DB_HOST = "localhost"
DB_PORT = "5432"
PRICE_STEP = 100


class ReportError(Exception):
    pass


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Продажи за N дней до 2026-12-14 по товарам дороже N*100 рублей"
    )
    parser.add_argument("key", help="Ключ_Студента, например Brsmv07")
    parser.add_argument("n", type=int, help="Номер варианта N (он же число дней и шаг цены)")
    parser.add_argument("--verbose", action="store_true", help="Показать сгенерированный SQL")
    return parser.parse_args()


def schema_for(key: str) -> str:
    if not KEY_PATTERN.match(key):
        raise ReportError(f"Некорректный Ключ_Студента: {key!r}")
    return key.lower()


def build_sql(schema: str, key: str, n: int) -> str:
    if n < 0:
        raise ReportError("N не может быть отрицательным")
    if n > 3650:
        raise ReportError("N слишком велик, период больше 10 лет")
    threshold = n * PRICE_STEP
    period_start = BASE_DATE - datetime.timedelta(days=n)
    header = (
        f"-- {key}: продажи за {n} дн. до {BASE_DATE.isoformat()}, "
        f"цена > {threshold} руб., схема {schema}"
    )
    perimeter = "\n".join([
        f"SELECT 'detail', i.name, s.sale_date, s.quantity, i.price, s.quantity * i.price",
        f"FROM {schema}.Sales s",
        f"JOIN {schema}.Items i ON i.id = s.item_id",
        f"WHERE s.sale_date BETWEEN DATE '{period_start.isoformat()}' AND DATE '{BASE_DATE.isoformat()}'",
        f"  AND i.price > {threshold}",
        f"  AND i.keyword_tag LIKE '%{key}%'",
        f"ORDER BY s.sale_date, i.name;",
        "SELECT 'total', COUNT(*), COALESCE(SUM(s.quantity * i.price), 0)",
        f"FROM {schema}.Sales s",
        f"JOIN {schema}.Items i ON i.id = s.item_id",
        f"WHERE s.sale_date BETWEEN DATE '{period_start.isoformat()}' AND DATE '{BASE_DATE.isoformat()}'",
        f"  AND i.price > {threshold}",
        f"  AND i.keyword_tag LIKE '%{key}%';",
    ])
    return header + "\n" + perimeter


def run_sql(sql: str) -> list[list[str]]:
    command = [
        "psql", "-X", "-q", "-t", "-A", "-F", "|",
        "-h", DB_HOST, "-p", DB_PORT, "-U", DB_USER, "-d", DB_NAME,
        "-v", "ON_ERROR_STOP=1", "-f", "-",
    ]
    result = subprocess.run(command, input=sql, capture_output=True, text=True)
    if result.returncode != 0:
        raise ReportError(result.stderr.strip() or "psql завершился с ошибкой")
    return [line.split("|") for line in result.stdout.splitlines() if line.strip()]


def ensure_schema(schema: str) -> None:
    rows = run_sql(f"SELECT 1 FROM pg_namespace WHERE nspname = '{schema}';")
    if not rows:
        raise ReportError(f"Схема {schema} не найдена в базе {DB_NAME}")


def money(value: Decimal) -> str:
    whole, cents = f"{value:.2f}".split(".")
    groups = f"{int(whole):,}".replace(",", " ")
    return f"{groups},{cents} ₽"


def main() -> int:
    args = parse_args()
    try:
        schema = schema_for(args.key)
        ensure_schema(schema)
        sql = build_sql(schema, args.key, args.n)
        threshold = Decimal(args.n * PRICE_STEP)
        period_start = BASE_DATE - datetime.timedelta(days=args.n)

        if args.verbose:
            print("Сгенерированный SQL:")
            print(sql)
            print()

        rows = run_sql(sql)
        details: list[tuple[str, str, int, Decimal, Decimal]] = []
        operations = 0
        total = Decimal("0.00")
        for row in rows:
            if row[0] == "detail":
                details.append((row[1], row[2], int(row[3]), Decimal(row[4]), Decimal(row[5])))
            elif row[0] == "total":
                operations = int(row[1])
                total = Decimal(row[2])

        print(f"Ключ_Студента: {args.key}  (схема {schema})")
        print(f"N: {args.n}")
        print(f"Период: {period_start.isoformat()} .. {BASE_DATE.isoformat()}")
        print(f"Порог цены: строго больше {money(threshold)}")
        print()
        if details:
            for name, sale_date, quantity, price, sum_row in details:
                print(
                    f"{sale_date}  {name}  "
                    f"×{quantity} по {money(price)} = {money(sum_row)}"
                )
            print()
        else:
            print("Под условие не попала ни одна продажа.")
            print()

        print(f"Количество операций: {operations}")
        print(f"Итоговая сумма: {money(total)}")
        return 0
    except ReportError as error:
        print(f"Ошибка: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
