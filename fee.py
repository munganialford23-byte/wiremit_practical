def calculate_fee(amount):
  fee =amount * 0.03 
  if fee < 2:
    fee = 2 
  return round(fee,2)
