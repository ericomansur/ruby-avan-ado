require "json"

class BaseModel
  def self.arquivo
    "#{name.downcase}s.json"
  end

  def self.all
    return [] unless File.exist?(arquivo)

    JSON.parse(File.read(arquivo)).map do |attrs|
      new(**attrs.transform_keys(&:to_sym))
    end
  end

  def self.find(id)
    all.find { |obj| obj.id == id }
  end

  def save
    registros = self.class.all
    self.id ||= (registros.map(&:id).max || 0) + 1
    registros << self
    persistir(registros)
  end

  private

  def persistir(registros)
    dados = registros.map(&:to_h)
    File.write(self.class.arquivo, JSON.pretty_generate(dados))
  end
end

class Usuario < BaseModel
  attr_accessor :id, :nome, :email

  def initialize(id: nil, nome:, email:)
    raise "Nome inválido" if nome.strip.empty?
    raise "Email inválido" unless email.include?("@")

    @id = id
    @nome = nome
    @email = email
  end

  def to_h
    { id: @id, nome: @nome, email: @email }
  end
end

# ===== USO =====

begin
  usuario = Usuario.new(nome: "Eric", email: "ericmansur12@gmail.com")
  usuario.save

  Usuario.all.each do |u|
    puts "#{u.id} - #{u.nome} - #{u.email}"
  end

  encontrado = Usuario.find(1)
  puts "Encontrado: #{encontrado.nome}" if encontrado
rescue => e
  puts "Erro: #{e.message}"
end
